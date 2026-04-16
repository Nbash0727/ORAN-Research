/*
 * Copyright (C) 2018 - 2022 Xilinx, Inc.
 * Copyright (C) 2022 - 2024 Advanced Micro Devices, Inc.
 * All rights reserved.
 * (license header unchanged)
 */

#include <stdio.h>
#include "xparameters.h"
#include "netif/xadapter.h"
#include "platform.h"
#include "platform_config.h"
#include "lwipopts.h"
#include "xil_printf.h"
#include "sleep.h"
#include "lwip/priv/tcp_priv.h"
#include "lwip/init.h"
#include "lwip/inet.h"

/* DMA */
#include "xaxidma.h"
#include "xil_cache.h"

/* ------------------------------------------------------------------ */
/* DMA configuration                                                   */
/* ------------------------------------------------------------------ */
#define FFT_SIZE        512
#define N_FRAMES        64
#define N_ANTS          1

/* HDL: DMA_WORDS = FFT_SIZE * N_FRAMES = 512 * 64 = 32768 */
#define DMA_WORDS       (FFT_SIZE * N_FRAMES)

/* 32-bit complex sample: 16-bit I + 16-bit Q = 4 bytes */
#define BYTES_PER_WORD  (N_ANTS * 4)

/* Total bytes per OFDM burst: 32768 * 4 = 131072 bytes */
#define SAMPLE_SIZE     (DMA_WORDS * BYTES_PER_WORD)

#define DDR_BASEADDR    0x81000000
#define FRAME_BYTES     SAMPLE_SIZE
#define NUM_BUFFERS     4

/* AXI DMA device ID from xparameters.h */
#define DMA_DEV_ID      XPAR_XAXIDMA_0_BASEADDR

XAxiDma AxiDma0;   /* global DMA instance */

#if LWIP_IPV6==1
#include "lwip/ip6_addr.h"
#include "lwip/ip6.h"
#else
#if LWIP_DHCP==1
#include "lwip/dhcp.h"
extern volatile int dhcp_timoutcntr;
#endif
#define DEFAULT_IP_ADDRESS  "192.168.1.10"
#define DEFAULT_IP_MASK     "255.255.255.0"
#define DEFAULT_GW_ADDRESS  "192.168.1.1"
#endif /* LWIP_IPV6 */

extern volatile int TcpFastTmrFlag;
extern volatile int TcpSlowTmrFlag;

void platform_enable_interrupts(void);
void start_application(void);
void print_app_header(void);

struct netif server_netif;

/* ------------------------------------------------------------------ */
/* IP print helpers                                                    */
/* ------------------------------------------------------------------ */
#if LWIP_IPV6==1
static void print_ipv6(char *msg, ip_addr_t *ip)
{
    print(msg);
    xil_printf(" %s\n\r", inet6_ntoa(*ip));
}
#else
static void print_ip(char *msg, ip_addr_t *ip)
{
    print(msg);
    xil_printf("%d.%d.%d.%d\r\n", ip4_addr1(ip), ip4_addr2(ip),
               ip4_addr3(ip), ip4_addr4(ip));
}

static void print_ip_settings(ip_addr_t *ip, ip_addr_t *mask, ip_addr_t *gw)
{
    print_ip("Board IP:       ", ip);
    print_ip("Netmask :       ", mask);
    print_ip("Gateway :       ", gw);
}

static void assign_default_ip(ip_addr_t *ip, ip_addr_t *mask, ip_addr_t *gw)
{
    int err;
    xil_printf("Configuring default IP %s \r\n", DEFAULT_IP_ADDRESS);
    err = inet_aton(DEFAULT_IP_ADDRESS, ip);
    if (!err) xil_printf("Invalid default IP address: %d\r\n", err);
    err = inet_aton(DEFAULT_IP_MASK, mask);
    if (!err) xil_printf("Invalid default IP MASK: %d\r\n", err);
    err = inet_aton(DEFAULT_GW_ADDRESS, gw);
    if (!err) xil_printf("Invalid default gateway address: %d\r\n", err);
}
#endif /* LWIP_IPV6 */

/* ------------------------------------------------------------------ */
/* DMA init                                                           */
/* ------------------------------------------------------------------ */
int init_dma(void)
{
    XAxiDma_Config *CfgPtr;
    int Status;

    CfgPtr = XAxiDma_LookupConfig(DMA_DEV_ID);
    if (!CfgPtr) {
        xil_printf("No config found for DMA 0\r\n");
        return XST_FAILURE;
    }

    Status = XAxiDma_CfgInitialize(&AxiDma0, CfgPtr);
    if (Status != XST_SUCCESS) {
        xil_printf("DMA 0 initialization failed: %d\r\n", Status);
        return XST_FAILURE;
    }

    XAxiDma_Reset(&AxiDma0);
    {
        int timeout = 10000;
        while (!XAxiDma_ResetIsDone(&AxiDma0)) {
            if (--timeout <= 0) {
                xil_printf("DMA reset timeout!\r\n");
                return XST_FAILURE;
            }
        }
    }

    XAxiDma_IntrDisable(&AxiDma0,
                        XAXIDMA_IRQ_ALL_MASK,
                        XAXIDMA_DEVICE_TO_DMA);

    xil_printf("DMA initialized. FRAME_BYTES=%d bytes (%d words x %d bytes)\r\n",
               FRAME_BYTES, DMA_WORDS, BYTES_PER_WORD);
    return XST_SUCCESS;
}

/* ------------------------------------------------------------------ */
/* One S2MM capture (non-infinite)                                    */
/* ------------------------------------------------------------------ */
int dma_capture_one_frame(u32 buf_index)
{
    u32 dest_addr = DDR_BASEADDR + (buf_index * FRAME_BYTES);

    int status = XAxiDma_SimpleTransfer(
        &AxiDma0,
        dest_addr,
        FRAME_BYTES,
        XAXIDMA_DEVICE_TO_DMA
    );

    if (status != XST_SUCCESS) {
        xil_printf("DMA S2MM transfer failed: %d\r\n", status);
        return XST_FAILURE;
    }

    while (XAxiDma_Busy(&AxiDma0, XAXIDMA_DEVICE_TO_DMA));

    Xil_DCacheInvalidateRange(dest_addr, FRAME_BYTES);

    xil_printf("Captured frame %d at 0x%08X\r\n", buf_index, dest_addr);

    return XST_SUCCESS;
}

/* ------------------------------------------------------------------ */
/* main                                                               */
/* ------------------------------------------------------------------ */
int main(void)
{
    struct netif *netif;
    unsigned char mac_ethernet_address[] = {
        0x00, 0x0a, 0x35, 0x00, 0x01, 0x02 };
    u32 buf_index = 0;

    netif = &server_netif;

    init_platform();

    xil_printf("\r\n\r\n");
    xil_printf("----- lwIP RAW Mode TCP Server + OFDM TX DMA Capture -----\r\n");

    if (init_dma() != XST_SUCCESS) {
        xil_printf("DMA init failed — halting.\r\n");
        cleanup_platform();
        return -1;
    }

    lwip_init();

    if (!xemac_add(netif, NULL, NULL, NULL, mac_ethernet_address,
                   PLATFORM_EMAC_BASEADDR)) {
        xil_printf("Error adding N/W interface\r\n");
        cleanup_platform();
        return -1;
    }

#if LWIP_IPV6==1
    netif->ip6_autoconfig_enabled = 1;
    netif_create_ip6_linklocal_address(netif, 1);
    netif_ip6_addr_set_state(netif, 0, IP6_ADDR_VALID);
    print_ipv6("\n\rlink local IPv6 address is:", &netif->ip6_addr[0]);
#endif

    netif_set_default(netif);

#ifndef SDT
    platform_enable_interrupts();
#endif

    netif_set_up(netif);

#if (LWIP_IPV6==0)
#if (LWIP_DHCP==1)
    dhcp_start(netif);
    dhcp_timoutcntr = 240;
    while (((netif->ip_addr.addr) == 0) && (dhcp_timoutcntr > 0))
        xemacif_input(netif);

    if (dhcp_timoutcntr <= 0) {
        if ((netif->ip_addr.addr) == 0) {
            xil_printf("ERROR: DHCP request timed out\r\n");
            assign_default_ip(&(netif->ip_addr),
                              &(netif->netmask), &(netif->gw));
        }
    }
#else
    assign_default_ip(&(netif->ip_addr), &(netif->netmask), &(netif->gw));
#endif
    print_ip_settings(&(netif->ip_addr), &(netif->netmask), &(netif->gw));
#endif

    xil_printf("\r\n");
    print_app_header();
    start_application();
    xil_printf("\r\n");

    xil_printf("Starting combined lwIP loop + DMA capture...\r\n");

    while (1) {
        if (TcpFastTmrFlag) {
            tcp_fasttmr();
            TcpFastTmrFlag = 0;
        }
        if (TcpSlowTmrFlag) {
            tcp_slowtmr();
            TcpSlowTmrFlag = 0;
        }

        xemacif_input(netif);

        //if (dma_capture_one_frame(buf_index) != XST_SUCCESS) {
        //    xil_printf("DMA capture error — stopping.\r\n");
        //    break;
        //}

        //buf_index = (buf_index + 1) % NUM_BUFFERS;
    }

    cleanup_platform();
    return 0;
}
