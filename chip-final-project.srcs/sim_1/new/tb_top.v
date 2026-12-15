`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:59:39 AM
// Design Name: 
// Module Name: tb_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module tb_top;
    reg clk;
    reg rst;
    reg [31:0] test_errors;
    reg test_passed;
    integer k;

    top DUT(.clk(clk), .rst(rst));

    initial clk = 0;
    always #5 clk = ~clk;

    task check_reg;
        input [4:0] idx;
        input [31:0] expected;
        begin
            if (DUT.RF.mem[idx] !== expected) begin
                $display("FAIL x%0d = %0d (expected %0d)", idx, DUT.RF.mem[idx], expected);
                test_errors = test_errors + 1;
            end else
                $display("PASS x%0d = %0d", idx, DUT.RF.mem[idx]);
        end
    endtask

    initial begin
        test_errors = 0;
        test_passed = 0;
        rst = 1;
        #12 rst = 0;
        repeat (60) @(posedge clk);
        #1;
        check_reg(6, 17);
        check_reg(1, 2);
        check_reg(10, 12);
        check_reg(14, 58);
        check_reg(15, 19);
        check_reg(16, 8);
        check_reg(17, 8);
        check_reg(18, 14);
        check_reg(19, 15);
        check_reg(20, 0);
        check_reg(21, 8);
        check_reg(22, 6);
        check_reg(23, 12);
        check_reg(24, 12);
        check_reg(25, 12);
        check_reg(26, 24);
        check_reg(27, 27);
        check_reg(29, 29);
        check_reg(30, 12);
        check_reg(28, 7);
        if (DUT.DMEM.mem[0] !== 8'h0c) begin $display("FAIL dmem[0]"); test_errors = test_errors + 1; end
        if (DUT.DMEM.mem[4] !== 8'h0c) begin $display("FAIL dmem[4]"); test_errors = test_errors + 1; end
        if (DUT.DMEM.mem[8] !== 8'h0c) begin $display("FAIL dmem[8]"); test_errors = test_errors + 1; end
        if (test_errors == 0) begin
            test_passed = 1;
            $display("ALL TESTS PASSED");
        end else begin
            test_passed = 0;
            $display("TESTS FAILED: %0d errors", test_errors);
        end
        #10 $finish;
    end
endmodule


