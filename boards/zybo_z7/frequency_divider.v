`timescale 1ns / 1ps

module frequency_divider (
    input wire clk,
    output reg overflow = 1'b0
    );
    
    reg [19:0] value = 20'd0;
    
    always @(posedge clk) begin
        if(value == 499999) begin
            overflow <= ~overflow;
            value <= 20'd0;
        end else begin
            value <= value + 1'b1;
        end
    end   
endmodule
