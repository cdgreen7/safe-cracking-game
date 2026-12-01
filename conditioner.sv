module Conditioner #(parameter DELAY = 1_500_000)(
        input   logic   i_CLK,
        input   logic   i_BUTTON,
        output  logic   o_CONDITIONED_BUTTON
    );

    logic   [31:0]  l_COUNTER             = 32'd0;
    logic           l_BUTTON_FIRST_FF     = 1'b0;
    logic           l_SYNCHRONIZED_BUTTON = 1'b0;
    logic           l_CONDITIONED_BUTTON  = 1'b0;

    always_ff @(posedge i_CLK)
    begin
        l_BUTTON_FIRST_FF     <= i_BUTTON;
        l_SYNCHRONIZED_BUTTON <= l_BUTTON_FIRST_FF;

        if (l_SYNCHRONIZED_BUTTON == l_CONDITIONED_BUTTON)
            l_COUNTER <= 0;
        else if (l_COUNTER < DELAY)
            l_COUNTER <= l_COUNTER + 1;
        else
            l_CONDITIONED_BUTTON <= l_SYNCHRONIZED_BUTTON;
    end

    assign o_CONDITIONED_BUTTON = l_CONDITIONED_BUTTON;

endmodule