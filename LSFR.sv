module LFSR(
        input   logic           i_CLK,
        output  logic   [15:0]  o_RAND
    );

    logic   [15:0]  l_Q = 16'd1;

    always_ff @(posedge i_CLK)
        l_Q <= {l_Q[5]^l_Q[3]^l_Q[2]^l_Q[0], l_Q[15:1]};

    assign o_RAND = l_Q;

endmodule