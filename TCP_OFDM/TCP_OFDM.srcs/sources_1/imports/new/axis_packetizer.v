`timescale 1ns / 1ps
module axis_packetizer #(
    parameter FFT_SIZE = 16
)(
    input  wire        clk,
    input  wire        rstn,
    input  wire [31:0] s_axis_tdata,
    input  wire        s_axis_tvalid,
    output wire        s_axis_tready,
    output wire [31:0] m_axis_tdata,
    output wire        m_axis_tvalid,
    output wire        m_axis_tlast,
    input  wire        m_axis_tready
);
    // Counter sized for FFT_SIZE
    reg [$clog2(FFT_SIZE)-1:0] counter;

    // Pass-through data and flow control
    assign s_axis_tready = m_axis_tready;
    assign m_axis_tdata  = s_axis_tdata;
    assign m_axis_tvalid = s_axis_tvalid;
    assign m_axis_tlast  = (counter == FFT_SIZE - 1) && s_axis_tvalid;

    always @(posedge clk) begin
        if (!rstn) begin
            counter <= 0;
        end else if (s_axis_tvalid && m_axis_tready) begin
            if (counter == FFT_SIZE - 1)
                counter <= 0;
            else
                counter <= counter + 1;
        end
    end
endmodule