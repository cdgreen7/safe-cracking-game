module PressDetector(
        input   logic   i_CLK,
        input   logic   i_BUTTON,
        output  logic   o_PRESS
    );

    logic l_PREV_BUTTON;

    always_ff @(posedge i_CLK)
        l_PREV_BUTTON <= i_BUTTON;

    assign o_PRESS = ({l_PREV_BUTTON, i_BUTTON} == 2'b01);

endmodule