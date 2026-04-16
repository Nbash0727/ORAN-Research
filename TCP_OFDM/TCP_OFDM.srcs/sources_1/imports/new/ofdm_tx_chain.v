`timescale 1ns / 1ps

module ofdm_tx_ip #(
    parameter integer FFT_SIZE = 512,   // Use 512 for 25 RB (300 active carriers)
    parameter integer N_FRAMES = 64
)(
    input  wire aclk,
    input  wire aresetn,
    // AXIS output to DMA
    output wire [31:0] m_axis_tdata,
    output wire        m_axis_tvalid,
    output wire        m_axis_tlast,
    input  wire        m_axis_tready,
    output wire [3:0]  led
);

    // -------------------------------------------------------------------------
    // 1. CONFIGURATION
    // -------------------------------------------------------------------------
    localparam DMA_WORDS = FFT_SIZE * N_FRAMES;

    wire [7:0]  scale_sch_tx = 8'b00_00_00_00;
    wire [15:0] cfg_ifft     = {7'b0000000, scale_sch_tx, 1'b0};

    // One-shot config pulse for FFT
    reg  config_sent;
    wire s_axis_config_tvalid;

    always @(posedge aclk) begin
        if (!aresetn)
            config_sent <= 1'b0;
        else if (!config_sent)
            config_sent <= 1'b1;
    end

    assign s_axis_config_tvalid = ~config_sent;

    // -------------------------------------------------------------------------
    // 2. Startup Timer
    // -------------------------------------------------------------------------
    reg [7:0] timer;
    reg       pipeline_en;

    always @(posedge aclk) begin
        if (!aresetn) begin
            timer       <= 0;
            pipeline_en <= 0;
        end else begin
            if (timer < 100) begin
                timer       <= timer + 1;
                pipeline_en <= 0;
            end else begin
                pipeline_en <= 1;
            end
        end
    end

    // -------------------------------------------------------------------------
    // 3. Bit Source (LFSR)
    // -------------------------------------------------------------------------
    reg [15:0] lfsr;
    reg        source_valid;
    wire       source_ready;

    wire lfsr_feedback = lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10];

    always @(posedge aclk) begin
        if (!aresetn)
            lfsr <= 16'hACE1;
        else if (source_valid && source_ready)
            lfsr <= {lfsr[14:0], lfsr_feedback};
    end

    wire source_bit = lfsr[15];

    always @(*) begin
        if (!aresetn)
            source_valid = 1'b0;
        else
            source_valid = pipeline_en;
    end

    // -------------------------------------------------------------------------
    // 4. QPSK Mapper
    // -------------------------------------------------------------------------
    wire [15:0] qam_real, qam_imag;
    wire        qam_valid, qam_ready, qam_tlast;

    qam_mapper #(
        .DATA_WIDTH(16),
        .FIXED_SCALE(1000)
    ) u_mapper (
        .clk(aclk),
        .rstn(aresetn),
        .mod_order(3'd4),               // QPSK
        .s_axis_tdata(source_bit),
        .s_axis_tvalid(source_valid),
        .s_axis_tready(source_ready),
        .s_axis_tlast(1'b0),
        .m_axis_tdata_real(qam_real),
        .m_axis_tdata_imag(qam_imag),
        .m_axis_tvalid(qam_valid),
        .m_axis_tready(qam_ready),
        .m_axis_tlast(qam_tlast)
    );

    wire [31:0] qam_combined = {qam_imag, qam_real};

    // -------------------------------------------------------------------------
    // 5. Packetizer
    // -------------------------------------------------------------------------
    wire [31:0] tx_in_data;
    wire        tx_in_valid, tx_in_last, tx_in_ready;

    axis_packetizer #(
        .FFT_SIZE(FFT_SIZE)
    ) u_packetizer (
        .clk(aclk),
        .rstn(aresetn),
        .s_axis_tdata(qam_combined),
        .s_axis_tvalid(qam_valid),
        .s_axis_tready(qam_ready),
        .m_axis_tdata(tx_in_data),
        .m_axis_tvalid(tx_in_valid),
        .m_axis_tlast(tx_in_last),
        .m_axis_tready(tx_in_ready)
    );

    // -------------------------------------------------------------------------
    // 6. IFFT (OFDM Modulation)
    // -------------------------------------------------------------------------
    wire [31:0] tx_out_data;
    wire        tx_out_valid, tx_out_last, tx_out_ready;

    xfft_0 ifft_tx (
        .aclk(aclk),
        .aresetn(aresetn),
        .s_axis_config_tdata(cfg_ifft),
        .s_axis_config_tvalid(s_axis_config_tvalid),
        .s_axis_config_tready(),
        .s_axis_data_tdata(tx_in_data),
        .s_axis_data_tvalid(tx_in_valid),
        .s_axis_data_tlast(tx_in_last),
        .s_axis_data_tready(tx_in_ready),
        .m_axis_data_tdata(tx_out_data),
        .m_axis_data_tvalid(tx_out_valid),
        .m_axis_data_tlast(tx_out_last),
        .m_axis_data_tready(tx_out_ready)
    );

    // -------------------------------------------------------------------------
    // 7. DMA TLAST Counter
    // -------------------------------------------------------------------------
    reg [15:0] dma_counter;

    always @(posedge aclk) begin
        if (!aresetn)
            dma_counter <= 0;
        else if (tx_out_valid && tx_out_ready) begin
            if (dma_counter == DMA_WORDS - 1)
                dma_counter <= 0;
            else
                dma_counter <= dma_counter + 1;
        end
    end

    wire frame_tlast = (dma_counter == DMA_WORDS - 1) && tx_out_valid;

    // -------------------------------------------------------------------------
    // 8. AXI Output (NO BEAMFORMING)
    // -------------------------------------------------------------------------
    assign m_axis_tdata  = tx_out_data;
    assign m_axis_tvalid = tx_out_valid;
    assign m_axis_tlast  = frame_tlast;
    assign tx_out_ready  = m_axis_tready;

    assign led = {m_axis_tready, m_axis_tvalid, tx_in_valid, source_valid};

endmodule

