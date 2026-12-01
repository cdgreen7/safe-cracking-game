module RotaryDecoder (
        input   logic       i_CLK,
        input   logic       i_RESET,
        input   logic       i_A,
        input   logic       i_B,
        output  logic       o_CW,
        output  logic       o_CCW
    );
    
    typedef enum logic [3:0] {I11,  I10,   I00,   I01,
                             CW11,  CW10,  CW00,  CW01,
                             CCW11, CCW10, CCW00, CCW01 } statetype;
    statetype state, nextstate;
    
    always_ff @ (posedge i_CLK)
    begin
        if (i_RESET)
            state <= I11;
        else
            state <= nextstate;
    end
    
    always_comb 
    begin
        nextstate = I11;
        
        case (state)
            I11, CW11, CCW11: 
            begin
                case({i_A, i_B})
                    2'b11: nextstate = I11;
                    2'b10: nextstate = CW10;
                    2'b00: nextstate = I00;
                    2'b01: nextstate = CCW01;
                    default: nextstate = I11;
                endcase
            end
            I10, CW10, CCW10: 
            begin
                case({i_A, i_B})
                    2'b11: nextstate = CCW11;
                    2'b10: nextstate = I10;
                    2'b00: nextstate = CW00;
                    2'b01: nextstate = I01;
                    default: nextstate = I11;
                endcase
            end
            I00, CW00, CCW00: 
            begin
                case({i_A, i_B})
                    2'b11: nextstate = I11;
                    2'b10: nextstate = CCW10;
                    2'b00: nextstate = I00;
                    2'b01: nextstate =  CW01;
                    default: nextstate = I11;
                endcase
            end
            I01, CW01, CCW01: 
            begin
                case({i_A, i_B})
                    2'b11: nextstate = CW11;
                    2'b10: nextstate = I10;
                    2'b00: nextstate = CCW00;
                    2'b01: nextstate = I01;
                    default: nextstate = I11;
                endcase
            end
            
            default: nextstate = I11;    
        endcase
    end
    
    always_comb
    begin
        o_CW  = 1'b0;
        o_CCW = 1'b0;
        
        case(state)
            CW11, CW10, CW00, CW01:
                o_CW = 1'b1;
                
            CCW11, CCW10, CCW00, CCW01:
                o_CCW = 1'b1;
            
            default:
            begin
                o_CW  = 1'b0;
                o_CCW = 1'b0;
            end
        endcase
    end           
endmodule