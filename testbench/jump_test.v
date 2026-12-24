`timescale 1ns / 1ps

module jump_test();

    reg cmp_res;
    reg [1:0] pc_op;
    wire jmp;
    
    integer errors = 0;
    
    jump dut (
        .cmp_res(cmp_res),
        .pc_op(pc_op),
        .jmp(jmp)
    );
    
    task check(input exp_jmp);
        begin
            #10;
            if(exp_jmp !== jmp) begin
                $display("ERROR: pc_op:%b cmp_res:%b | jmp:%b exp_jmp:%b", pc_op, cmp_res, jmp, exp_jmp);
                errors = errors + 1;
            end
        end
    endtask
    
    initial begin 
        // no jump
        cmp_res = 1'b1;
        pc_op = 2'b00;
        check(1'b0);
        
        cmp_res = 1'b0;
        pc_op = 2'b00;
        check(1'b0);
        
        // unconditional jump
        cmp_res = 1'b1;
        pc_op = 2'b01;
        check(1'b1);
        
        cmp_res = 1'b0;
        pc_op = 2'b01;
        check(1'b1);
        
        //jump if not zero
        cmp_res = 1'b1;
        pc_op = 2'b10;
        check(1'b0);
        
        cmp_res = 1'b0;
        pc_op = 2'b10;
        check(1'b1);
        
        //jump if zero
        cmp_res = 1'b1;
        pc_op = 2'b11;
        check(1'b1);
        
        cmp_res = 1'b0;
        pc_op = 2'b11;
        check(1'b0);
        
        if(errors == 0)
            $display("OK");
        else
            $display("ERRORS: %0d", errors);
        $finish;
    end
    
endmodule
