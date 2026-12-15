`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:53:04 AM
// Design Name: 
// Module Name: mem_wb_register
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


module mem_wb_register(
    input clk, rst,
    input [31:0] aluResult_in, memReadData_in,
    input [4:0] rd_in,
    input memToReg_in, regWrite_in,

    output reg [31:0] aluResult_out, memReadData_out,
    output reg [4:0] rd_out,
    output reg memToReg_out, regWrite_out
    );
    always @(posedge clk) begin
        if (rst) begin
            aluResult_out<=0; memReadData_out<=0; rd_out<=0;
            memToReg_out<=0; regWrite_out<=0;
        end else begin
            aluResult_out<=aluResult_in; memReadData_out<=memReadData_in; rd_out<=rd_in;
            memToReg_out<=memToReg_in; regWrite_out<=regWrite_in;
        end
    end
endmodule

