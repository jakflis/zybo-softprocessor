`timescale 1ns / 1ps

module registers_test();

    reg clk, rst;
    reg [2:0] d_op, rx_op, ry_op;
    reg [7:0] rd_data, pc_nxt;
    wire [7:0] pc_addr, rx_data, ry_data;
    integer errors = 0;
    
    registers dut (
        .clk(clk),
        .rst(rst),
        .d_op(d_op),
        .rx_op(rx_op),
        .ry_op(ry_op),
        .rd_data(rd_data),
        .pc_nxt(pc_nxt),
        .pc_addr(pc_addr),
        .rx_data(rx_data),
        .ry_data(ry_data)
    );
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    
    task reset();
        begin
            rst = 1'b1;
            repeat (2) @(negedge clk);
            rst = 1'b0;
        end
    endtask
    
    task check(input [7:0] exp_pc, input [7:0] exp_rx, input [7:0] exp_ry);
        begin 
            if(exp_pc !== pc_addr) begin
                $display("ERROR: pc_addr:%b | exp_pc:%b", pc_addr, exp_pc);
                errors = errors + 1;
            end 
            if (exp_rx !== rx_data) begin
                $display("ERROR: rx_data:%b | exp_rx:%b", rx_data, exp_rx);
                errors = errors + 1;
            end 
            if(exp_ry !== ry_data) begin
                $display("ERROR: ry_data:%b | exp_ry:%b", ry_data, exp_ry);
                errors = errors + 1;
            end
        end
    endtask
    
    initial begin
        // init
        rst     = 1'b1;
        d_op    = 3'b110;
        rx_op   = 3'b000;
        ry_op   = 3'b000;
        rd_data = 8'd0;
        pc_nxt  = 8'd0;

        // reset
        reset();
        rx_op = 3'b000; ry_op = 3'b001; #1; check(8'd0, 8'd0, 8'd0); 
        rx_op = 3'b010; ry_op = 3'b011; #1; check(8'd0, 8'd0, 8'd0); 
        rx_op = 3'b100; ry_op = 3'b101; #1; check(8'd0, 8'd0, 8'd0); 
        rx_op = 3'b110; ry_op = 3'b111; #1; check(8'd0, 8'd0, 8'd0);

        // non-zero values and increment pc
        @(negedge clk); d_op = 3'b000; rd_data = 8'd10; pc_nxt = 8'd1; rx_op = 3'b000; ry_op = 3'b111;
        @(posedge clk); #1; check(8'd1, 8'd10, 8'd1);
        @(negedge clk); d_op = 3'b001; rd_data = 8'd11; pc_nxt = 8'd2; rx_op = 3'b001; ry_op = 3'b000;
        @(posedge clk); #1; check(8'd2, 8'd11, 8'd10);
        @(negedge clk); d_op = 3'b010; rd_data = 8'd12; pc_nxt = 8'd3; rx_op = 3'b010; ry_op = 3'b001;
        @(posedge clk); #1; check(8'd3, 8'd12, 8'd11);
        @(negedge clk); d_op = 3'b011; rd_data = 8'd13; pc_nxt = 8'd4; rx_op = 3'b011; ry_op = 3'b010;
        @(posedge clk); #1; check(8'd4, 8'd13, 8'd12);
        @(negedge clk); d_op = 3'b100; rd_data = 8'd14; pc_nxt = 8'd5; rx_op = 3'b100; ry_op = 3'b011;
        @(posedge clk); #1; check(8'd5, 8'd14, 8'd13);
        @(negedge clk); d_op = 3'b101; rd_data = 8'd15; pc_nxt = 8'd6; rx_op = 3'b101; ry_op = 3'b100;
        @(posedge clk); #1; check(8'd6, 8'd15, 8'd14);

        // r6 test
        @(negedge clk); d_op = 3'b110; rd_data = 8'd255; pc_nxt = 8'd7; rx_op = 3'b110; ry_op = 3'b101;
        @(posedge clk); #1; check(8'd7, 8'd0, 8'd15);

        // pc takes pc_nxt
        @(negedge clk); d_op = 3'b111; pc_nxt = 8'd100; rd_data = 8'd50; rx_op = 3'b111; ry_op = 3'b111;
        @(posedge clk); #1; check(8'd100, 8'd100, 8'd100);

        // no clk edge
        @(negedge clk); d_op = 3'b110; pc_nxt = 8'd100;
        rx_op = 3'b000; ry_op = 3'b001; #1; check(8'd100, 8'd10, 8'd11);
        rx_op = 3'b010; ry_op = 3'b011; #1; check(8'd100, 8'd12, 8'd13);
        rx_op = 3'b100; ry_op = 3'b101; #1; check(8'd100, 8'd14, 8'd15);

        // x value test
        @(negedge clk); rx_op = 3'bxxx; ry_op = 3'bxxx;
        #1; check(8'd100, 8'bx, 8'bx);

        // mid run reset
        @(negedge clk);
        reset;
        d_op = 3'b110; pc_nxt = 8'd0;
        rx_op = 3'b000; ry_op = 3'b001; #1; check(8'd0, 8'd0, 8'd0);
        rx_op = 3'b010; ry_op = 3'b011; #1; check(8'd0, 8'd0, 8'd0);
        rx_op = 3'b100; ry_op = 3'b101; #1; check(8'd0, 8'd0, 8'd0);
        rx_op = 3'b110; ry_op = 3'b111; #1; check(8'd0, 8'd0, 8'd0);

        if (errors == 0)
            $display("OK");
        else
            $display("ERRORS: %0d", errors);

        $finish;
    end
             
endmodule
