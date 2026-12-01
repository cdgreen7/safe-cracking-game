module DialCounter(
        input   logic           i_CLK,
        input   logic           i_RESET,
        input   logic           i_CLEAR,
        input   logic           i_CW,
        input   logic           i_CCW,
        output  logic   [6:0]   o_VALUE
    );

    logic signed [2:0] l_STEPS;

    always_ff @(posedge i_CLK)
    begin
        if (i_RESET || i_CLEAR)
        begin
            l_STEPS <= 3'sd0;
            o_VALUE <= 7'd0;
        end
        else if (i_CW)
        begin
            if (l_STEPS == 3'sd3)
            begin
                l_STEPS <= 3'sd0;
                if (o_VALUE == 7'd99) o_VALUE <= 7'd0;
                else                  o_VALUE <= o_VALUE + 7'd1;
            end
            else
                l_STEPS <= l_STEPS + 3'sd1;
        end
        else if (i_CCW)
        begin
            if (l_STEPS == -3'sd3)
            begin
                l_STEPS <= 3'sd0;
                if (o_VALUE == 7'd0) o_VALUE <= 7'd99;
                else                 o_VALUE <= o_VALUE - 7'd1;
            end
            else
                l_STEPS <= l_STEPS - 3'sd1;
        end
    end

endmodule