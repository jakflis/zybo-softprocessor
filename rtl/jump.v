`timescale 1ns / 1ps

module jump(
    input wire cmp_res,
    input wire [1:0] pc_op,
    output reg jmp
    );
    
    always @(*) begin : jump_unit
        case(pc_op)
            2'b00: 
                jmp = 1'b0;  // no jump
            2'b01:
                jmp = 1'b1;  // unconditional jump 
            2'b10:
                jmp = ~cmp_res; // jump if not zero
            2'b11:
                jmp = cmp_res; // jump if zero
            default: 
                jmp = 1'bx;
        endcase
    end
endmodule
