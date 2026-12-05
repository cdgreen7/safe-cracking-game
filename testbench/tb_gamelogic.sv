// Testbench for GameLogic using a test vector file (lecture 08 style).
// Inputs are applied just after each rising edge; outputs are checked on the falling edge.
module tb_gamelogic();
    logic        clk = 0;
    logic        reset, submit, match, timer_zero;
    logic        idle, playing, opened, win, lose;
    logic        timer_en, load_timer, clear_dial, new_target, penalty;
    logic [1:0]  locks;
    logic [4:0]  stateExpected, ctrlExpected;
    logic [1:0]  locksExpected;
    logic [31:0] vectornum, errors;
    logic [15:0] testvectors[0:10000];

    GameLogic #(.PAUSE(2)) gameLogicInstance(
        .i_CLK(clk), .i_RESET(reset), .i_SUBMIT(submit), .i_MATCH(match), .i_TIMER_ZERO(timer_zero),
        .o_IDLE(idle), .o_PLAYING(playing), .o_OPENED(opened), .o_WIN(win), .o_LOSE(lose),
        .o_TIMER_EN(timer_en), .o_LOAD_TIMER(load_timer), .o_CLEAR_DIAL(clear_dial),
        .o_NEW_TARGET(new_target), .o_PENALTY(penalty), .o_LOCKS(locks));

    // clk starts at 0 in its declaration, so there is no edge at time 0
    always #5 clk = ~clk;

    initial
        begin
            $readmemb("gamelogic.tv", testvectors);
            vectornum = 0; errors = 0;
        end

    // apply test vector inputs just after the rising edge of the clock
    always @(posedge clk)
        begin
            #1;
            {reset, submit, match, timer_zero, stateExpected, ctrlExpected, locksExpected} = testvectors[vectornum];
        end

    // check results on the falling edge of the clock
    always @(negedge clk)
        begin
            if ({idle, playing, opened, win, lose} !== stateExpected ||
                {timer_en, load_timer, clear_dial, new_target, penalty} !== ctrlExpected ||
                locks !== locksExpected)
            begin
                $display("Error: vector %0d inputs=%b", vectornum, {reset, submit, match, timer_zero});
                $display("       state=%b ctrl=%b locks=%b (%b %b %b expected)",
                         {idle, playing, opened, win, lose}, {timer_en, load_timer, clear_dial, new_target, penalty}, locks,
                         stateExpected, ctrlExpected, locksExpected);
                errors = errors + 1;
            end
            vectornum = vectornum + 1;
            if (testvectors[vectornum] === 16'bx)   // check for end of file
            begin
                $display("%d tests completed with %d errors", vectornum, errors);
                $finish;
            end
        end
endmodule
