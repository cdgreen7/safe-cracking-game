module GameLogic #(parameter PAUSE = 150_000_000)(
        input   logic           i_CLK,
        input   logic           i_RESET,
        input   logic           i_SUBMIT,
        input   logic           i_MATCH,
        input   logic           i_TIMER_ZERO,
        output  logic           o_IDLE,
        output  logic           o_PLAYING,
        output  logic           o_OPENED,
        output  logic           o_WIN,
        output  logic           o_LOSE,
        output  logic           o_TIMER_EN,
        output  logic           o_LOAD_TIMER,
        output  logic           o_CLEAR_DIAL,
        output  logic           o_NEW_TARGET,
        output  logic           o_PENALTY,
        output  logic   [1:0]   o_LOCKS
    );

    typedef enum logic [2:0] {IDLE, PLAY, OPENED, WIN, LOSE} statetype;
    statetype state, nextState;

    logic   [31:0]  l_PAUSE_COUNTER;
    logic           l_PAUSE_DONE;
    logic           l_CORRECT;

    assign l_CORRECT    = i_SUBMIT & i_MATCH & ~i_TIMER_ZERO;
    assign l_PAUSE_DONE = (l_PAUSE_COUNTER == PAUSE - 1);

    always_ff @(posedge i_CLK)
    begin
        if (i_RESET) state <= IDLE;
        else         state <= nextState;
    end

    always_comb
        case(state)
            IDLE:       if (i_SUBMIT)                           nextState = PLAY;
                        else                                    nextState = IDLE;
            PLAY:       if (i_TIMER_ZERO)                       nextState = LOSE;
                        else if (l_CORRECT && o_LOCKS == 2'd2)  nextState = WIN;
                        else if (l_CORRECT)                     nextState = OPENED;
                        else                                    nextState = PLAY;
            OPENED:     if (l_PAUSE_DONE)                       nextState = PLAY;
                        else                                    nextState = OPENED;
            WIN:        if (i_SUBMIT)                           nextState = IDLE;
                        else                                    nextState = WIN;
            LOSE:       if (i_SUBMIT)                           nextState = IDLE;
                        else                                    nextState = LOSE;
            default:                                            nextState = IDLE;
        endcase

    always_ff @(posedge i_CLK)
    begin
        if (i_RESET)
        begin
            o_LOCKS         <= 2'd0;
            l_PAUSE_COUNTER <= 32'd0;
        end
        else
        begin
            if (state == IDLE && i_SUBMIT)
                o_LOCKS <= 2'd0;
            else if (state == PLAY && l_CORRECT)
                o_LOCKS <= o_LOCKS + 2'd1;

            if (state == OPENED)
                l_PAUSE_COUNTER <= l_PAUSE_COUNTER + 32'd1;
            else
                l_PAUSE_COUNTER <= 32'd0;
        end
    end

    always_comb
    begin
        o_IDLE     = 1'b0;
        o_PLAYING  = 1'b0;
        o_OPENED   = 1'b0;
        o_WIN      = 1'b0;
        o_LOSE     = 1'b0;
        o_TIMER_EN = 1'b0;
        case(state)
            IDLE:    o_IDLE = 1'b1;
            PLAY:    begin o_PLAYING = 1'b1; o_TIMER_EN = 1'b1; end
            OPENED:  o_OPENED = 1'b1;
            WIN:     o_WIN = 1'b1;
            LOSE:    o_LOSE = 1'b1;
            default: o_IDLE = 1'b1;
        endcase
    end

    assign o_LOAD_TIMER = (state == IDLE) & i_SUBMIT;
    assign o_CLEAR_DIAL = (state == IDLE) & i_SUBMIT;
    assign o_NEW_TARGET = ((state == IDLE) & i_SUBMIT) | ((state == OPENED) & l_PAUSE_DONE);
    assign o_PENALTY    = (state == PLAY) & i_SUBMIT & ~i_MATCH & ~i_TIMER_ZERO;

endmodule