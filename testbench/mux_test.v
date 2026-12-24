`timescale 1ns / 1ps

module mux_test();

    reg [7:0] a, b;
    reg op;
    wire [7:0] out;
    integer errors = 0;
    
    mux dut (
        .a(a),
        .b(b),
        .op(op),
        .out(out)
    );
    
    task check(input [7:0] exp_out);
        begin
            #1;
            if(exp_out !== out) begin
                $display("ERROR: exp_out:%b | out:%b", exp_out, out);
                errors = errors + 1;
            end 
        end
    endtask
    
    initial begin
        op = 1'b0; a = 8'hAA; b = 8'hBB;
        check(8'hAA);
        b = 8'hCC; 
        check(8'hAA);
        
        op = 1'b1; a = 8'hDD; b = 8'hEE;
        check(8'hEE);
        a = 8'hAF;
        check(8'hEE);
        
        op = 1'bx; a = 8'hBA; b = 8'hCB;
        check(8'bx);
        
        if (errors == 0)
            $display("OK");
        else
            $display("ERRORS: %0d", errors);

        $finish;
    end
        
endmodule
