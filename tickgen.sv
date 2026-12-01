module TickGen #(parameter COUNT = 100_000_000)(
        input   logic   i_CLK,
        input   logic   i_RESET,
        output  logic   o_TICK
    );

    logic   [31:0]  l_COUNTER;

    always_ff @(posedge i_CLK)
        if (i_RESET || l_COUNTER == COUNT - 1)
            l_COUNTER <= 32'd0;
        else
            l_COUNTER <= l_COUNTER + 32'd1;

    assign o_TICK = (l_COUNTER == COUNT - 1);

endmodule