`timescale 1ns / 1ps

module mux(
    input wire [7:0] a,
    input wire [7:0] b,
    input wire op,
    output reg [7:0] out
    );
    
    always @(*) begin 
        case (op) 
            1'b0:
                out = a;
            1'b1:
                out = b;
            default:
                out = 8'bx;
        endcase
    end
endmodule
