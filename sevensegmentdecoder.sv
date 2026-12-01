module SevenSegmentDecoder(
        input   logic           i_CLK,
        input   logic   [19:0]  i_DIGITS,
        output  logic   [3:0]   o_ANODES,
        output  logic   [6:0]   o_SEGMENTS
    );

    logic   [20:0]  l_COUNTER;
    always_ff @(posedge i_CLK)
        l_COUNTER <= l_COUNTER + 1;

    logic   [1:0]   l_SLOW_COUNTER;
    assign l_SLOW_COUNTER = l_COUNTER[20:19];

    logic   [3:0]   l_ENABLE_DIGIT;
    logic   [4:0]   l_DIGIT_TO_DISPLAY;
    always_comb
    begin
        case(l_SLOW_COUNTER)
            2'b00: begin
                l_ENABLE_DIGIT     = 4'b1000;
                l_DIGIT_TO_DISPLAY = i_DIGITS[19:15];
            end
            2'b01: begin
                l_ENABLE_DIGIT     = 4'b0100;
                l_DIGIT_TO_DISPLAY = i_DIGITS[14:10];
            end
            2'b10: begin
                l_ENABLE_DIGIT     = 4'b0010;
                l_DIGIT_TO_DISPLAY = i_DIGITS[9:5];
            end
            default: begin
                l_ENABLE_DIGIT     = 4'b0001;
                l_DIGIT_TO_DISPLAY = i_DIGITS[4:0];
            end
        endcase
    end

    logic   [6:0]   l_SEGMENTS_TO_LIGHT;
    always_comb
    begin
        case(l_DIGIT_TO_DISPLAY)
            5'd0:  l_SEGMENTS_TO_LIGHT = 7'b1111110;
            5'd1:  l_SEGMENTS_TO_LIGHT = 7'b0110000;
            5'd2:  l_SEGMENTS_TO_LIGHT = 7'b1101101;
            5'd3:  l_SEGMENTS_TO_LIGHT = 7'b1111001;
            5'd4:  l_SEGMENTS_TO_LIGHT = 7'b0110011;
            5'd5:  l_SEGMENTS_TO_LIGHT = 7'b1011011;
            5'd6:  l_SEGMENTS_TO_LIGHT = 7'b1011111;
            5'd7:  l_SEGMENTS_TO_LIGHT = 7'b1110000;
            5'd8:  l_SEGMENTS_TO_LIGHT = 7'b1111111;
            5'd9:  l_SEGMENTS_TO_LIGHT = 7'b1111011;
            5'd10: l_SEGMENTS_TO_LIGHT = 7'b1110111;
            5'd11: l_SEGMENTS_TO_LIGHT = 7'b0011111;
            5'd12: l_SEGMENTS_TO_LIGHT = 7'b1001110;
            5'd13: l_SEGMENTS_TO_LIGHT = 7'b0111101;
            5'd14: l_SEGMENTS_TO_LIGHT = 7'b1001111;
            5'd15: l_SEGMENTS_TO_LIGHT = 7'b1000111;
            5'd16: l_SEGMENTS_TO_LIGHT = 7'b0001110;
            5'd17: l_SEGMENTS_TO_LIGHT = 7'b0010101;
            5'd18: l_SEGMENTS_TO_LIGHT = 7'b1100111;
            5'd19: l_SEGMENTS_TO_LIGHT = 7'b0000101;
            5'd20: l_SEGMENTS_TO_LIGHT = 7'b0000001;
            default: l_SEGMENTS_TO_LIGHT = 7'b0000000;
        endcase
    end

    assign o_ANODES   = ~l_ENABLE_DIGIT;
    assign o_SEGMENTS = ~{l_SEGMENTS_TO_LIGHT[0],
                          l_SEGMENTS_TO_LIGHT[1],
                          l_SEGMENTS_TO_LIGHT[2],
                          l_SEGMENTS_TO_LIGHT[3],
                          l_SEGMENTS_TO_LIGHT[4],
                          l_SEGMENTS_TO_LIGHT[5],
                          l_SEGMENTS_TO_LIGHT[6]};
endmodule