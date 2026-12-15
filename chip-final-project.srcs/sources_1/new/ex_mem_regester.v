`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:44:53 AM
// Design Name: 
// Module Name: ex_mem_regester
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


module ex_mem_register(
    input clk, rst,
    input [31:0] aluResult_in, writeData_in,
    input [4:0] rd_in,
    input [2:0] funct3_in,
    input memWrite_in, memToReg_in, regWrite_in,

    output reg [31:0] aluResult_out, writeData_out,
    output reg [4:0] rd_out,
    output reg [2:0] funct3_out,
    output reg memWrite_out, memToReg_out, regWrite_out
    );
    always @(posedge clk) begin
        if (rst) begin
            aluResult_out<=0; writeData_out<=0; rd_out<=0; funct3_out<=0;
            memWrite_out<=0; memToReg_out<=0; regWrite_out<=0;
        end else begin
            aluResult_out<=aluResult_in; writeData_out<=writeData_in;
            rd_out<=rd_in; funct3_out<=funct3_in;
            memWrite_out<=memWrite_in; memToReg_out<=memToReg_in; regWrite_out<=regWrite_in;
        end
    end
endmodule

