`timescale 1ns / 1ps

module alu_test();
    reg [7:0] a;
    reg [7:0] b;
    reg [1:0] alu_op;
    wire [7:0] alu_res;
    wire cmp_res;
    
    alu dut(
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .alu_res(alu_res),
        .cmp_res(cmp_res)
    );
    
    integer errors = 0;
    
    task check(input reg [7:0] exp_res, input reg exp_cmp);
        begin
            #10;
            if(alu_res !== exp_res || cmp_res !== exp_cmp) begin
                $display("ERROR: op=%b a=%b b=%b | res=%b cmp=%b | exp_res=%b cmp=%b", alu_op, a, b, alu_res, cmp_res, exp_res, exp_cmp);
                errors = errors + 1;
            end
        end
    endtask
    
    initial begin
        // AND
        a = 8'b1111_0000;
        b = 8'b0011_1010;
        alu_op = 2'b00;
        check(8'b0011_0000, 1'b0);
        
        // ADD with carry
        a = 8'b1111_1111;
        b = 8'b0000_0001;
        alu_op = 2'b01;
        check(8'b0000_0000, 1'b0);
        
        // ==0 
        a = 8'b0000_0000;
        b = 8'b1111_1111;
        alu_op = 2'b10;
        check(8'b0000_0001, 1'b1);
        
        a = 8'b0000_1111;
        b = 8'b0000_0000;
        alu_op = 2'b10;
        check(8'b0000_0000, 1'b0);
        
        // pass b
        a = 8'b0000_0000;
        b = 8'b1010_0101;
        alu_op = 2'b11;
        check(8'b1010_0101, 1'b1);
        
        a = 8'b1000_0001;
        b = 8'b1111_1111;
        alu_op = 2'b11;
        check(8'b1111_1111, 1'b0);
        
        if(errors == 0)
            $display("OK");
        else
            $display("LICZBA BLEDOW: %0d", errors);
        $finish;
    end      
endmodule
