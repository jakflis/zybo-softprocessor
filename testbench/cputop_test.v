`timescale 1ns / 1ps

module cputop_test();

    reg clk;
    reg [7:0] gpi;
    wire [7:0] gpo;
    integer errors = 0;
    
    localparam integer LED_CYCLES = 100;
    
    cputop dut (
        .clk(clk),
        .gpi(gpi),
        .gpo(gpo)
    );
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    task gpo_check (input [7:0] exp_gpo, input integer cycles);
        integer i;
        begin
            for (i = 0; i< cycles; i= i+1) begin  
                @(negedge clk);
                #1;
                if (gpo !== exp_gpo) begin
                    $display("ERROR @%0t: gpo=%h (exp %h)", $time, gpo, exp_gpo);
                    errors = errors + 1;
                end
            end
        end
    endtask
    
    task gpo_wait(input [7:0]   exp_gpo, input integer max_cycles);
        integer i;
        reg     found;
        begin
            found = 1'b0;
            for (i = 0; i < max_cycles && !found; i = i + 1) begin
                @(negedge clk);
                #1;
                if (gpo === exp_gpo)
                    found = 1'b1;
            end
            if (!found) begin
                $display("TIMEOUT @%0t: no gpo=%h (current %h)", $time, exp_gpo, gpo);
                errors = errors + 1;
            end
        end
    endtask         
    
    initial begin
        gpi = 8'h00;
        gpo_check(8'h00, 1);              // reset
        gpo_check(8'h01, 1);              
    
        repeat (2) begin
            gpo_check(8'h01, LED_CYCLES - 1); 
    
            gpo_check(8'h02, 10);         // LED1 czeka na SW0
            gpi[0] = ~gpi[0];                         // przełącz SW0 (0->1, potem 1->0)
            gpo_wait(8'h04, 8);                   // 1. cykl LED2
    
            gpo_check(8'h04, LED_CYCLES - 1); // reszta czasu LED2 (łącznie 100)
    
            gpo_check(8'h08, 10);         // LED3 czeka na SW1
            gpi[1] = ~gpi[1];                         // przełącz SW1 (0->1, potem 1->0)
            gpo_wait(8'h01, 8);                   // powrót na 1. cykl LED0
        end
    
        $display("ERRORS: %0d", errors);
        $finish;
    end

    /*
     task check(
        input [7:0] exp_pc,
        input [7:0] exp_r0,
        input [7:0] exp_r1,
        input [7:0] exp_r2,
        input [7:0] exp_r3,
        input [7:0] exp_r4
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
        end
    endtask */

   /* initial begin
        //    pc     r0     r1     r2     r3     r4     
        check(8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00); // reset
        check(8'h01, 8'h34, 8'h00, 8'h00, 8'h00, 8'h00); // [0]  movi R0, 0x34
        check(8'h02, 8'h34, 8'h34, 8'h00, 8'h00, 8'h00); // [1]  mov R1, R0
        check(8'h03, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00); // [2]  mov R2, R1
        check(8'h05, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00); // [3]  jumpi 0x5
        check(8'h06, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00); // [5]  jz R1, 0x7 (not taken)
        check(8'h04, 8'h34, 8'h34, 8'h34, 8'h00, 8'h00); // [6]  jnz R1, 0x4 (taken)
        check(8'h05, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00); // [4]  movi R1, 0x0
        check(8'h07, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00); // [5]  jz R1, 0x7 (taken)
        check(8'h08, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00); // [7]  nop
        check(8'h09, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00); // [8]  nop
        check(8'h0a, 8'h34, 8'h00, 8'h34, 8'h00, 8'h00); // [9]  nop
        check(8'h0b, 8'h34, 8'h05, 8'h34, 8'h00, 8'h00); // [10] addi R1, 0x5
        check(8'h0c, 8'h34, 8'h05, 8'h34, 8'h39, 8'h00); // [11] add R3, R1, R2
        check(8'h0d, 8'h34, 8'h05, 8'h34, 8'h39, 8'h39); // [12] and R4, R3, R3
        check(8'h0e, 8'h34, 8'h05, 8'h34, 8'h39, 8'h39); // [13] andi R5, R2, 0x34
        check(8'h0f, 8'h34, 8'h05, 8'h34, 8'h39, 8'h01); // [14] movi R4, 0x1
        check(8'h10, 8'h34, 8'h05, 8'h02, 8'h39, 8'h01); // [15] load R2, R4
        check(8'h11, 8'h34, 8'h01, 8'h02, 8'h39, 8'h01); // [16] loadi R1, 0x0
        check(8'h00, 8'h34, 8'h01, 8'h02, 8'h39, 8'h01); // [17] jump R6 (ry_op=110)

        if (errors == 0)
            $display("OK");
        else
            $display("ERRORS: %0d", errors);

        $finish;
    end */
            
endmodule
