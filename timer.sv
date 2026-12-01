module Timer #(parameter START_TENS = 4'd6, START_ONES = 4'd0)(
        input   logic           i_CLK,
        input   logic           i_RESET,
        input   logic           i_LOAD,
        input   logic           i_EN,
        input   logic           i_TICK,
        input   logic           i_PENALTY,
        output  logic   [3:0]   o_TENS,
        output  logic   [3:0]   o_ONES,
        output  logic           o_ZERO
    );

    assign o_ZERO = (o_TENS == 4'd0) && (o_ONES == 4'd0);

    always_ff @(posedge i_CLK)
    begin
        if (i_RESET || i_LOAD)
        begin
            o_TENS <= START_TENS;
            o_ONES <= START_ONES;
        end
        else if (i_PENALTY)
        begin
            if (o_ONES >= 4'd5)
                o_ONES <= o_ONES - 4'd5;
            else if (o_TENS != 4'd0)
            begin
                o_TENS <= o_TENS - 4'd1;
                o_ONES <= o_ONES + 4'd5;
            end
            else
                o_ONES <= 4'd0;
        end
        else if (i_EN && i_TICK && !o_ZERO)
        begin
            if (o_ONES == 4'd0)
            begin
                o_TENS <= o_TENS - 4'd1;
                o_ONES <= 4'd9;
            end
            else
                o_ONES <= o_ONES - 4'd1;
        end
    end

endmodule