`timescale 1ns / 1ps

module cputop(
    input wire clk,
    input wire [7:0] gpi,
    output wire [7:0] gpo
    );
    
    reg rst = 1'b1;
    always @(posedge clk) begin
        rst <= 1'b0;
    end
    
    wire [31:0] instr;
    wire [2:0] d_op, rx_op, ry_op;
    wire [1:0] pc_op, alu_op;
    wire imm_op, rd_op, pc_jmp, cmp_res;
    wire [7:0] imm, pc_inc, pc_nxt, pc_addr;
    wire [7:0] rx_data, ry_data, alu_res, imm_mux_out, rd_data, d_mem_data;
    
    assign imm = instr[7:0];
    assign d_op = instr[10:8];
    assign rd_op = instr[11];
    assign ry_op = instr[14:12];
    assign imm_op = instr[15];
    assign rx_op = instr[18:16];
    assign alu_op = instr[21:20];
    assign pc_op = instr[25:24];
    
    d_mem data_memory (
        .address(alu_res),
        .data(d_mem_data)
    );
    
    mux rd_mux (
        .a(alu_res),
        .b(d_mem_data),
        .op(rd_op),
        .out(rd_data)
    );
    
    assign pc_inc = pc_addr + 8'd1;
    mux pc_mux (
        .a(pc_inc),
        .b(alu_res),
        .op(pc_jmp),
        .out(pc_nxt)
    );
    
    jump jmp_unit (
        .cmp_res(cmp_res),
        .pc_op(pc_op),
        .jmp(pc_jmp)
    );
        
    mux imm_mux (
        .a(ry_data),
        .b(imm),
        .op(imm_op),
        .out(imm_mux_out)
    );
    
    alu alu_unit (
        .a(rx_data),
        .b(imm_mux_out),
        .alu_op(alu_op),
        .alu_res(alu_res),
        .cmp_res(cmp_res)
    );
    
    registers reg_unit (
        .clk(clk),
        .rst(rst),
        .rd_data(rd_data),
        .pc_nxt(pc_nxt),
        .d_op(d_op),
        .rx_op(rx_op),
        .ry_op(ry_op),
        .gpi(gpi),
        .pc_addr(pc_addr),
        .rx_data(rx_data),
        .ry_data(ry_data),
        .gpo(gpo)
    );
    
    i_mem instr_memory (
        .address(pc_addr),
        .data(instr)
    );
    
endmodule