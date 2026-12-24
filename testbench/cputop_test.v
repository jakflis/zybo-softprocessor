`timescale 1ns / 1ps

module cputop_test();

    reg clk;
    integer errors = 0;
    
    cputop dut (
        .clk(clk)
    );
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
     task check(
        input [7:0] exp_pc,
        input [7:0] exp_r0,
        input [7:0] exp_r1,
        input [7:0] exp_r2,
        input [7:0] exp_r3,
        input [7:0] exp_r4,
        input [7:0] exp_r5
    );
        begin
            @(negedge clk);
            if (exp_pc !== dut.pc_addr) begin
                $display("ERROR @%0t: pc=%h (exp %h)", $time, dut.pc_addr, exp_pc);
                errors = errors + 1;
            end
            if (exp_r0 !== dut.reg_unit.r0) begin
                $display("ERROR @%0t: r0=%h (exp %h)", $time, dut.reg_unit.r0, exp_r0);
                errors = errors + 1;
            end
            if (exp_r1 !== dut.reg_unit.r1) begin
                $display("ERROR @%0t: r1=%h (exp %h)", $time, dut.reg_unit.r1, exp_r1);
                errors = errors + 1;
            end
            if (exp_r2 !== dut.reg_unit.r2) begin
                $display("ERROR @%0t: r2=%h (exp %h)", $time, dut.reg_unit.r2, exp_r2);
                errors = errors + 1;
            end
            if (exp_r3 !== dut.reg_unit.r3) begin
                $display("ERROR @%0t: r3=%h (exp %h)", $time, dut.reg_unit.r3, exp_r3);
                errors = errors + 1;
            end
            if (exp_r4 !== dut.reg_unit.r4) begin
                $display("ERROR @%0t: r4=%h (exp %h)", $time, dut.reg_unit.r4, exp_r4);
                errors = errors + 1;
            end
            if (exp_r5 !== dut.reg_unit.r5) begin
                $display("ERROR @%0t: r5=%h (exp %h)", $time, dut.reg_unit.r5, exp_r5);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        //    pc     r0     r1     r2     r3     r4     r5
        check(8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00); // reset
        check(8'h01, 8'h34, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00); // [0]  movi R0, 0x34
        check(8'h02, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00, 8'h00); // [1]  mov R1, R0
        check(8'h03, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00); // [2]  mov R2, R1
        check(8'h05, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00); // [3]  jumpi 0x5
        check(8'h06, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00); // [5]  jz R1, 0x7 (not taken)
        check(8'h04, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00); // [6]  jnz R1, 0x4 (taken)
        check(8'h05, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00, 8'h00); // [4]  movi R1, 0x0
        check(8'h07, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00, 8'h00); // [5]  jz R1, 0x7 (taken)
        check(8'h08, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00, 8'h00); // [7]  nop
        check(8'h09, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00, 8'h00); // [8]  nop
        check(8'h0a, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00, 8'h00); // [9]  nop
        check(8'h0b, 8'h34, 8'h05, 8'h34, 8'h00, 8'h00, 8'h00); // [10] addi R1, 0x5
        check(8'h0c, 8'h34, 8'h05, 8'h34, 8'h39, 8'h00, 8'h00); // [11] add R3, R1, R2
        check(8'h0d, 8'h34, 8'h05, 8'h34, 8'h39, 8'h39, 8'h00); // [12] and R4, R3, R3
        check(8'h0e, 8'h34, 8'h05, 8'h34, 8'h39, 8'h39, 8'h34); // [13] andi R5, R2, 0x34
        check(8'h0f, 8'h34, 8'h05, 8'h34, 8'h39, 8'h01, 8'h34); // [14] movi R4, 0x1
        check(8'h10, 8'h34, 8'h05, 8'h02, 8'h39, 8'h01, 8'h34); // [15] load R2, R4
        check(8'h11, 8'h34, 8'h01, 8'h02, 8'h39, 8'h01, 8'h34); // [16] loadi R1, 0x0
        check(8'h00, 8'h34, 8'h01, 8'h02, 8'h39, 8'h01, 8'h34); // [17] jump R6 (ry_op=110)

        if (errors == 0)
            $display("OK");
        else
            $display("ERRORS: %0d", errors);

        $finish;
    end
            
endmodule
