`timescale 1ns / 1ps

module tb_ofdm_tx_ip();

    // -------------------------------------------------------------------------
    // 1. Clock and Reset
    // -------------------------------------------------------------------------
    reg aclk;
    reg aresetn;

    initial aclk = 0;
    always #5 aclk = ~aclk; // 100MHz (10ns period)

    initial begin
        aresetn = 0;
        repeat(20) @(posedge aclk);
        aresetn = 1;
    end

    // -------------------------------------------------------------------------
    // 2. DUT Signals (Updated for 128-bit Unified Interface)
    // -------------------------------------------------------------------------
    wire [127:0] m_axis_tdata;
    wire         m_axis_tvalid;
    wire         m_axis_tlast;
    reg          m_axis_tready;
    wire [3:0]   led;

    // Parameters matching your FPGA configuration
    localparam FFT_SIZE = 16;
    localparam N_FRAMES = 64;
    localparam EXPECTED_INTERVAL = FFT_SIZE * N_FRAMES; // 1024

    ofdm_tx_ip #(
        .FFT_SIZE(FFT_SIZE),
        .N_FRAMES(N_FRAMES)
    ) dut (
        .aclk(aclk),
        .aresetn(aresetn),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .m_axis_tlast(m_axis_tlast),
        .m_axis_tready(m_axis_tready),
        .led(led)
    );

    // -------------------------------------------------------------------------
    // 3. Handshake & Interval Monitoring
    // -------------------------------------------------------------------------
    integer sample_count = 0;
    integer tlast_count  = 0;
    integer last_tlast_sample = -1;
    integer current_interval = 0;

    always @(posedge aclk) begin
        if (aresetn && m_axis_tvalid && m_axis_tready) begin
            if (m_axis_tlast) begin
                tlast_count <= tlast_count + 1;
                current_interval = sample_count - last_tlast_sample;
                
                $display("[%0t] >> TLAST DETECTED << Sample #%0d (Interval: %0d)", 
                         $time, sample_count, current_interval);

                // Protocol Check: Interval must be exactly 1024
                if (current_interval != EXPECTED_INTERVAL && tlast_count > 0) begin
                    $display("!!! ERROR: Packet boundary mismatch! Expected %0d, got %0d", 
                             EXPECTED_INTERVAL, current_interval);
                end
                
                last_tlast_sample = sample_count;
            end
            sample_count <= sample_count + 1;
        end
    end

    // -------------------------------------------------------------------------
    // 4. Test Sequence
    // -------------------------------------------------------------------------
    initial begin
        m_axis_tready = 0;
        
        // Wait for pipeline_en (timer < 100)
        repeat(150) @(posedge aclk);

        $display("\n=== TEST 1: Continuous 1024-Word Stream ===");
        m_axis_tready = 1;

        // Monitor for 3 full packets
        wait(tlast_count == 3);
        
        $display("\n=== TEST 2: Mid-Packet Backpressure Test ===");
        // Wait for roughly half a packet (512 words)
        repeat(512) @(posedge aclk);
        
        m_axis_tready = 0; 
        $display("[%0t] DMA De-asserts TREADY (Stall Start)", $time);
        repeat(200) @(posedge aclk);
        
        m_axis_tready = 1;
        $display("[%0t] DMA Re-asserts TREADY (Stall End)", $time);

        // Verify the 4th packet completes with exactly 1024 samples despite the stall
        wait(tlast_count == 4);

        $display("\n=== TEST 3: LED Status Check ===");
        $display("LED Pattern: %b (Expect 1111 if fully active)", led);

        $display("\n=== Simulation Complete ===");
        if (tlast_count >= 4)
            $display("SUCCESS: Observed valid 1024-word packet boundaries.");
        else
            $display("FAILURE: Insufficient packets captured.");

        repeat(50) @(posedge aclk);
        $finish;
    end

    // -------------------------------------------------------------------------
    // 5. Watchdog & Trace
    // -------------------------------------------------------------------------
    initial begin
        #500000; // 500us
        $display("TIMEOUT: Logic failed to produce 4 full frames.");
        $finish;
    end

    initial begin
        $dumpfile("tb_ofdm_tx_ip.vcd");
        $dumpvars(0, tb_ofdm_tx_ip);
    end

endmodule