module Synchronizer(
        input   logic   i_CLK,
        input   logic   i_D,
        output  logic   o_Q
    );

    logic l_D2;

    always_ff @(posedge i_CLK)
    begin
        l_D2 <= i_D;
        o_Q  <= l_D2;
    end

endmodule