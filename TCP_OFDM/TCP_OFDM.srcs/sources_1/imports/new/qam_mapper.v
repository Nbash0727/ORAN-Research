`timescale 1ns / 1ps

module qam_mapper #(
    parameter DATA_WIDTH = 16,     // Width of I and Q outputs
    parameter FIXED_SCALE = 100  // Represents magnitude 1.0 in fixed point
)(
    input  wire                  clk,
    input  wire                  rstn,
    
    // Configuration
    input  wire [2:0]            mod_order,    // 2 = BPSK, 4 = QPSK
    
    // Input Stream (Serial Bits)
    input  wire                  s_axis_tdata, // Single bit input
    input  wire                  s_axis_tvalid,
    output reg                   s_axis_tready,
    input  wire                  s_axis_tlast, // Pass through packet boundaries
    
    // Output Stream (Complex Symbols)
    output reg [DATA_WIDTH-1:0]  m_axis_tdata_real,
    output reg [DATA_WIDTH-1:0]  m_axis_tdata_imag,
    output reg                   m_axis_tvalid,
    input  wire                  m_axis_tready,
    output reg                   m_axis_tlast
);

    // ------------------------------------------------------------
    // Constants for Fixed Point Amplitudes
    // ------------------------------------------------------------
    // BPSK: Magnitude 1.0 on Real axis
    localparam signed [DATA_WIDTH-1:0] BPSK_AMP = FIXED_SCALE;
    
    // QPSK: Magnitude 1.0 / sqrt(2) approx 0.707 * Scale
    localparam signed [DATA_WIDTH-1:0] QPSK_AMP = (FIXED_SCALE * 0.7071);

    // ------------------------------------------------------------
    // Internal State
    // ------------------------------------------------------------
    reg       qpsk_buf_bit;      // Stores the LSB for QPSK
    reg       qpsk_buf_valid;    // Flag indicating we have 1 bit stored
    reg       qpsk_stored_tlast; // Stores tlast if it arrived with the first bit
    
    // ------------------------------------------------------------
    // Main Logic
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (!rstn) begin
            m_axis_tvalid     <= 1'b0;
            m_axis_tdata_real <= 0;
            m_axis_tdata_imag <= 0;
            m_axis_tlast      <= 0;
            s_axis_tready     <= 1'b0;
            qpsk_buf_valid    <= 1'b0;
            qpsk_buf_bit      <= 1'b0;
            qpsk_stored_tlast <= 1'b0;
        end else begin
            // Default Ready State
            s_axis_tready <= m_axis_tready; // Simple backpressure passthrough

            // Clear valid if consumer accepted data
            if (m_axis_tready && m_axis_tvalid) begin
                m_axis_tvalid <= 1'b0;
                m_axis_tlast  <= 1'b0;
            end

            // Processing Logic
            if (s_axis_tvalid && s_axis_tready) begin
                
                // ==========================
                // BPSK MODE (ModOrder == 2)
                // ==========================
                if (mod_order == 3'd2) begin
                    m_axis_tvalid <= 1'b1;
                    m_axis_tlast  <= s_axis_tlast;
                    
                    // Logic: 0 -> -1, 1 -> +1
                    if (s_axis_tdata == 1'b0)
                        m_axis_tdata_real <= -BPSK_AMP;
                    else
                        m_axis_tdata_real <=  BPSK_AMP;
                        
                    m_axis_tdata_imag <= 0; // BPSK has no Imaginary component
                end 
                
                // ==========================
                // QPSK MODE (ModOrder == 4)
                // ==========================
                else if (mod_order == 3'd4) begin
                    if (!qpsk_buf_valid) begin
                        // CYCLE 1: Store LSB (Real Part)
                        qpsk_buf_bit      <= s_axis_tdata;
                        qpsk_stored_tlast <= s_axis_tlast;
                        qpsk_buf_valid    <= 1'b1;
                        m_axis_tvalid     <= 1'b0; // No output yet
                    end else begin
                        // CYCLE 2: Combine with MSB (Imag Part) and Output
                        m_axis_tvalid <= 1'b1;
                        // Determine TLAST: logical OR of current and stored (safe assumption for packets)
                        m_axis_tlast  <= s_axis_tlast | qpsk_stored_tlast;
                        
                        // Map LSB (Stored) to Real
                        if (qpsk_buf_bit == 1'b0)
                            m_axis_tdata_real <= -QPSK_AMP;
                        else
                            m_axis_tdata_real <=  QPSK_AMP;

                        // Map MSB (Current) to Imag
                        if (s_axis_tdata == 1'b0)
                            m_axis_tdata_imag <= -QPSK_AMP;
                        else
                            m_axis_tdata_imag <=  QPSK_AMP;

                        // Reset buffer
                        qpsk_buf_valid <= 1'b0; 
                    end
                end
            end
        end
    end

endmodule
