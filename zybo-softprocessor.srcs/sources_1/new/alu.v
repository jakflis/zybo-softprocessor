`timescale 1ns / 1ps

module alu(
    input wire [7:0] a,
    input wire [7:0] b,
    input wire [1:0] alu_op,
    output reg [7:0] alu_res,
    output wire cmp_res
    );
    
    assign cmp_res = (a == 8'd0);
    
    always @(*) begin : alu_mux_4_1
        case (alu_op)
            2'b00: 
                alu_res = a & b;
            2'b01: 
                alu_res = a + b;
            2'b10: 
                alu_res = {7'b0, cmp_res};
            2'b11: 
                alu_res = b;
            default: 
                alu_res = 8'd0;
        endcase
    end
endmodule
