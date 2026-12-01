module DistanceFromGuess(
        input   logic   [6:0]   i_GUESS,
        input   logic   [6:0]   i_TARGET,
        output  logic   [11:0]  o_LEDS,
        output  logic           o_MATCH
    );

    logic   [6:0]   l_DIFF;
    logic   [6:0]   l_DIST;

    always_comb
    begin
        if (i_GUESS >= i_TARGET) l_DIFF = i_GUESS - i_TARGET;
        else                     l_DIFF = i_TARGET - i_GUESS;

        if (l_DIFF > 7'd50) l_DIST = 7'd100 - l_DIFF;
        else                l_DIST = l_DIFF;

        if      (l_DIST == 7'd0)  o_LEDS = 12'b1111_1111_1111;
        else if (l_DIST <= 7'd1)  o_LEDS = 12'b0111_1111_1111;
        else if (l_DIST <= 7'd2)  o_LEDS = 12'b0011_1111_1111;
        else if (l_DIST <= 7'd3)  o_LEDS = 12'b0001_1111_1111;
        else if (l_DIST <= 7'd5)  o_LEDS = 12'b0000_1111_1111;
        else if (l_DIST <= 7'd7)  o_LEDS = 12'b0000_0111_1111;
        else if (l_DIST <= 7'd10) o_LEDS = 12'b0000_0011_1111;
        else if (l_DIST <= 7'd14) o_LEDS = 12'b0000_0001_1111;
        else if (l_DIST <= 7'd19) o_LEDS = 12'b0000_0000_1111;
        else if (l_DIST <= 7'd26) o_LEDS = 12'b0000_0000_0111;
        else if (l_DIST <= 7'd35) o_LEDS = 12'b0000_0000_0011;
        else if (l_DIST <= 7'd45) o_LEDS = 12'b0000_0000_0001;
        else                      o_LEDS = 12'b0000_0000_0000;

        o_MATCH = (l_DIST == 7'd0);
    end

endmodule