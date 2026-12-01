module Top #(parameter DEBOUNCE = 1_500_000, TICK = 100_000_000, PAUSE = 150_000_000, FLASH = 30_000_000)(
        input   logic           clk,
        input   logic           btnC,
        input   logic           btnU,
        input   logic   [2:0]   JA,
        output  logic   [15:0]  led,
        output  logic   [6:0]   seg,
        output  logic           dp,
        output  logic   [3:0]   an
    );

    localparam logic [4:0] c_A     = 5'd10;
    localparam logic [4:0] c_D     = 5'd13;
    localparam logic [4:0] c_E     = 5'd14;
    localparam logic [4:0] c_F     = 5'd15;
    localparam logic [4:0] c_L     = 5'd16;
    localparam logic [4:0] c_N     = 5'd17;
    localparam logic [4:0] c_P     = 5'd18;
    localparam logic [4:0] c_O     = 5'd0;
    localparam logic [4:0] c_S     = 5'd5;
    localparam logic [4:0] c_DASH  = 5'd20;
    localparam logic [4:0] c_BLANK = 5'd31;

    logic l_RESET, l_A, l_B, l_CW, l_CCW;

    Synchronizer syncReset( .i_CLK( clk ), .i_D( btnU ),  .o_Q( l_RESET ) );
    Synchronizer syncA(     .i_CLK( clk ), .i_D( JA[0] ), .o_Q( l_A ) );
    Synchronizer syncB(     .i_CLK( clk ), .i_D( JA[1] ), .o_Q( l_B ) );

    RotaryDecoder rotaryDecoderInstance(
        .i_CLK( clk ),
        .i_RESET( l_RESET ),
        .i_A( l_A ),
        .i_B( l_B ),
        .o_CW( l_CW ),
        .o_CCW( l_CCW ) );

    logic [6:0] l_DIAL;
    logic       l_CLEAR_DIAL;

    DialCounter dialCounterInstance(
        .i_CLK( clk ),
        .i_RESET( l_RESET ),
        .i_CLEAR( l_CLEAR_DIAL ),
        .i_CW( l_CW ),
        .i_CCW( l_CCW ),
        .o_VALUE( l_DIAL ) );

    logic l_BTNC_CLEAN, l_ENC_BTN_CLEAN, l_BTNC_PRESS, l_ENC_BTN_PRESS, l_SUBMIT;

    Conditioner #(.DELAY( DEBOUNCE )) conditionerBtnC(   .i_CLK( clk ), .i_BUTTON( btnC ),  .o_CONDITIONED_BUTTON( l_BTNC_CLEAN ) );
    Conditioner #(.DELAY( DEBOUNCE )) conditionerEncBtn( .i_CLK( clk ), .i_BUTTON( JA[2] ), .o_CONDITIONED_BUTTON( l_ENC_BTN_CLEAN ) );

    PressDetector pressBtnC(   .i_CLK( clk ), .i_BUTTON( l_BTNC_CLEAN ),    .o_PRESS( l_BTNC_PRESS ) );
    PressDetector pressEncBtn( .i_CLK( clk ), .i_BUTTON( l_ENC_BTN_CLEAN ), .o_PRESS( l_ENC_BTN_PRESS ) );

    assign l_SUBMIT = l_BTNC_PRESS | l_ENC_BTN_PRESS;

    logic [15:0] l_RAND;
    logic [6:0]  l_TARGET, l_NEW_TARGET, l_BASE, l_OFFSET;
    logic [7:0]  l_SUM;
    logic        l_NEW_TARGET_EN;

    LFSR lfsrInstance( .i_CLK( clk ), .o_RAND( l_RAND ) );

    assign l_BASE       = l_CLEAR_DIAL ? 7'd0 : l_DIAL;
    assign l_OFFSET     = (l_RAND[5:0] >= 6'd60) ? {1'b0, l_RAND[5:0] - 6'd60} : {1'b0, l_RAND[5:0]};
    assign l_SUM        = {1'b0, l_BASE} + 8'd20 + {1'b0, l_OFFSET};
    assign l_NEW_TARGET = (l_SUM >= 8'd100) ? 7'(l_SUM - 8'd100) : l_SUM[6:0];

    always_ff @(posedge clk)
        if      (l_RESET)         l_TARGET <= 7'd50;
        else if (l_NEW_TARGET_EN) l_TARGET <= l_NEW_TARGET;

    logic [11:0] l_BAR;
    logic        l_MATCH;

    DistanceFromGuess distanceFromGuessInstance(
        .i_GUESS( l_DIAL ),
        .i_TARGET( l_TARGET ),
        .o_LEDS( l_BAR ),
        .o_MATCH( l_MATCH ) );

    logic       l_TICK, l_LOAD_TIMER, l_TIMER_EN, l_PENALTY, l_TIMER_ZERO;
    logic [3:0] l_TIME_TENS, l_TIME_ONES;

    TickGen #(.COUNT( TICK )) tickGenInstance(
        .i_CLK( clk ),
        .i_RESET( l_RESET | l_LOAD_TIMER ),
        .o_TICK( l_TICK ) );

    Timer timerInstance(
        .i_CLK( clk ),
        .i_RESET( l_RESET ),
        .i_LOAD( l_LOAD_TIMER ),
        .i_EN( l_TIMER_EN ),
        .i_TICK( l_TICK ),
        .i_PENALTY( l_PENALTY ),
        .o_TENS( l_TIME_TENS ),
        .o_ONES( l_TIME_ONES ),
        .o_ZERO( l_TIMER_ZERO ) );

    logic       l_IDLE, l_PLAYING, l_OPENED, l_WIN, l_LOSE;
    logic [1:0] l_LOCKS;

    GameLogic #(.PAUSE( PAUSE )) gameLogicInstance(
        .i_CLK( clk ),
        .i_RESET( l_RESET ),
        .i_SUBMIT( l_SUBMIT ),
        .i_MATCH( l_MATCH ),
        .i_TIMER_ZERO( l_TIMER_ZERO ),
        .o_IDLE( l_IDLE ),
        .o_PLAYING( l_PLAYING ),
        .o_OPENED( l_OPENED ),
        .o_WIN( l_WIN ),
        .o_LOSE( l_LOSE ),
        .o_TIMER_EN( l_TIMER_EN ),
        .o_LOAD_TIMER( l_LOAD_TIMER ),
        .o_CLEAR_DIAL( l_CLEAR_DIAL ),
        .o_NEW_TARGET( l_NEW_TARGET_EN ),
        .o_PENALTY( l_PENALTY ),
        .o_LOCKS( l_LOCKS ) );

    logic [25:0] l_BLINK_COUNTER = 26'd0;
    logic        l_BLINK;
    logic [24:0] l_FLASH_COUNTER;
    logic        l_FLASH;

    always_ff @(posedge clk)
    begin
        l_BLINK_COUNTER <= l_BLINK_COUNTER + 26'd1;

        if (l_RESET)
            l_FLASH_COUNTER <= 25'd0;
        else if (l_PENALTY)
            l_FLASH_COUNTER <= 25'(FLASH);
        else if (l_FLASH_COUNTER != 25'd0)
            l_FLASH_COUNTER <= l_FLASH_COUNTER - 25'd1;
    end

    assign l_BLINK = l_BLINK_COUNTER[25];
    assign l_FLASH = (l_FLASH_COUNTER != 25'd0);

    logic [2:0] l_LOCK_LEDS;
    assign l_LOCK_LEDS = {l_LOCKS == 2'd3, l_LOCKS >= 2'd2, l_LOCKS >= 2'd1};

    always_comb
    begin
        if      (l_PLAYING) led = {l_LOCK_LEDS, l_FLASH, l_BAR};
        else if (l_OPENED)  led = {l_LOCK_LEDS, 1'b0, {12{l_BLINK}}};
        else if (l_WIN)     led = {16{l_BLINK}};
        else if (l_LOSE)    led = {l_LOCK_LEDS, 13'b0};
        else                led = 16'b0;
    end

    logic [4:0] l_DIAL_TENS, l_DIAL_ONES, l_TARGET_TENS, l_TARGET_ONES, l_TIME_T, l_TIME_O;
    assign l_DIAL_TENS   = 5'(l_DIAL / 10);
    assign l_DIAL_ONES   = 5'(l_DIAL % 10);
    assign l_TARGET_TENS = 5'(l_TARGET / 10);
    assign l_TARGET_ONES = 5'(l_TARGET % 10);
    assign l_TIME_T      = {1'b0, l_TIME_TENS};
    assign l_TIME_O      = {1'b0, l_TIME_ONES};

    logic [19:0] l_DIGITS;

    always_comb
    begin
        if (l_PLAYING)
        begin
            if (l_TIME_TENS == 4'd0 && l_BLINK)
                l_DIGITS = {c_BLANK, c_BLANK, l_DIAL_TENS, l_DIAL_ONES};
            else
                l_DIGITS = {l_TIME_T, l_TIME_O, l_DIAL_TENS, l_DIAL_ONES};
        end
        else if (l_OPENED)
            l_DIGITS = {c_O, c_P, c_E, c_N};
        else if (l_WIN)
            l_DIGITS = l_BLINK ? {c_D, c_O, c_N, c_E} : {c_BLANK, c_BLANK, l_TIME_T, l_TIME_O};
        else if (l_LOSE)
            l_DIGITS = l_BLINK ? {c_L, c_O, c_S, c_E} : {c_DASH, c_DASH, l_TARGET_TENS, l_TARGET_ONES};
        else
            l_DIGITS = {c_S, c_A, c_F, c_E};
    end

    assign dp = 1'b1;

    SevenSegmentDecoder sevenSegmentDecoderInstance(
        .i_CLK( clk ),
        .i_DIGITS( l_DIGITS ),
        .o_ANODES( an ),
        .o_SEGMENTS( seg ) );

endmodule