`timescale 1ns / 1ps

module registers(
    input wire clk,
    input wire rst,
    input wire [7:0] rd_data,
    input wire [7:0] pc_nxt,
    input wire [2:0] d_op,
    input wire [2:0] rx_op,
    input wire [2:0] ry_op,
    output reg [7:0] pc_addr,
    output reg [7:0] rx_data,
    output reg [7:0] ry_data
    );
    
    reg [7:0] r0, r1, r2, r3, r4, r5;
    wire [7:0] r6, r7;
    assign r6 = 8'b0;
    assign r7 = pc_addr;
    
    always @(posedge clk) begin : reg_write
        if (rst) begin
            r0 <= 8'b0;
            r1 <= 8'b0;
            r2 <= 8'b0;
            r3 <= 8'b0;
            r4 <= 8'b0;
            r5 <= 8'b0;
            pc_addr <= 8'b0;
        end else begin
            pc_addr <= pc_nxt;
            case (d_op)
                3'b000:
                    r0 <= rd_data;
                3'b001:
                    r1 <= rd_data;
                3'b010:
                    r2 <= rd_data;
                3'b011:
                    r3 <= rd_data;
                3'b100:
                    r4 <= rd_data;
                3'b101:
                    r5 <= rd_data;
                default: ;
            endcase
        end 
    end
            
    always @(*) begin : rx_mux
        case (rx_op)
            3'b000:
                rx_data = r0;
            3'b001:
                rx_data = r1;
            3'b010:
                rx_data = r2;
            3'b011:
                rx_data = r3;
            3'b100:
                rx_data = r4;
            3'b101:
                rx_data = r5;
            3'b110:
                rx_data = r6;
            3'b111:
                rx_data = r7;
            default: 
                rx_data = 8'bx;
        endcase
    end
    
    always @(*) begin : ry_mux
        case (ry_op)
            3'b000:
                ry_data = r0;
            3'b001:
                ry_data = r1;
            3'b010:
                ry_data = r2;
            3'b011:
                ry_data = r3;
            3'b100:
                ry_data = r4;
            3'b101:
                ry_data = r5;
            3'b110:
                ry_data = r6;
            3'b111:
                ry_data = r7;
            default: 
                ry_data = 8'bx;
        endcase
    end    
endmodule
    