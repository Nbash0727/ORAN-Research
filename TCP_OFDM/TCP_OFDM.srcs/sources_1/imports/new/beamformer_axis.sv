module beamformer_axis #(
    parameter integer N_ANT = 4,
    parameter integer DW    = 16,
    parameter integer WQ    = 12
)(
    input  wire                  clk,
    input  wire                  rstn,
    input  wire [2*DW-1:0]       s_axis_tdata,
    input  wire                  s_axis_tvalid,
    input  wire                  s_axis_tlast,
    output wire                  s_axis_tready,
    output wire [N_ANT*2*DW-1:0] m_axis_tdata,
    output wire                  m_axis_tvalid,
    output wire                  m_axis_tlast,
    input  wire                  m_axis_tready
);
    // Single tready drives backpressure directly
    assign s_axis_tready = m_axis_tready;

    wire signed [DW-1:0] xr = s_axis_tdata[DW-1:0];
    wire signed [DW-1:0] xi = s_axis_tdata[2*DW-1:DW];

    wire signed [DW-1:0] wr [0:N_ANT-1];
    wire signed [DW-1:0] wi [0:N_ANT-1];

    generate
        if (N_ANT >= 1) begin : W0
            assign wr[0] = 16'sd32767;
            assign wi[0] = 16'sd0;
        end
        if (N_ANT >= 2) begin : W1
            assign wr[1] = 16'sd23170;
            assign wi[1] = 16'sd23170;
        end
        if (N_ANT >= 3) begin : W2
            assign wr[2] = 16'sd0;
            assign wi[2] = 16'sd32767;
        end
        if (N_ANT >= 4) begin : W3
            assign wr[3] = -16'sd23170;
            assign wi[3] =  16'sd23170;
        end
    endgenerate

    genvar k;
    generate
        for (k = 0; k < N_ANT; k = k + 1) begin : G_BF
            wire signed [31:0] p_xr_wr = xr * wr[k];
            wire signed [31:0] p_xi_wi = xi * wi[k];
            wire signed [31:0] p_xr_wi = xr * wi[k];
            wire signed [31:0] p_xi_wr = xi * wr[k];
            wire signed [31:0] yr32 = p_xr_wr - p_xi_wi;
            wire signed [31:0] yi32 = p_xr_wi + p_xi_wr;
            wire signed [DW-1:0] yr = yr32 >>> WQ;
            wire signed [DW-1:0] yi = yi32 >>> WQ;
            assign m_axis_tdata[(k+1)*2*DW-1 : k*2*DW] = {yi, yr};
        end
    endgenerate

    // Single valid and last - all antenna outputs are computed combinatorially
    // from the same input sample, so they are always valid/last together
    assign m_axis_tvalid = s_axis_tvalid;
    assign m_axis_tlast  = s_axis_tlast;

endmodule