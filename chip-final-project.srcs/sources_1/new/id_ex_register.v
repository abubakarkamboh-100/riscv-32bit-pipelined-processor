`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:48:41 AM
// Design Name: 
// Module Name: id_ex_register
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


module id_ex_register(
    input clk, rst, bubble, flush,
    input [31:0] pc_in, regData1_in, regData2_in, imm_i_in, imm_s_in, imm_b_in,
    input [4:0] rs1_in, rs2_in, rd_in,
    input [2:0] funct3_in,
    input [6:0] opcode_in,
    input [4:0] aluControl_in,
    input [1:0] aluSource_in,
    input branch_in, memRead_in, memWrite_in, memToReg_in, regWrite_in,

    output reg [31:0] pc_out, regData1_out, regData2_out, imm_i_out, imm_s_out, imm_b_out,
    output reg [4:0] rs1_out, rs2_out, rd_out,
    output reg [2:0] funct3_out,
    output reg [6:0] opcode_out,
    output reg [4:0] aluControl_out,
    output reg [1:0] aluSource_out,
    output reg branch_out, memRead_out, memWrite_out, memToReg_out, regWrite_out
    );
    always @(posedge clk) begin
        if (rst || flush || bubble) begin
            pc_out<=0; regData1_out<=0; regData2_out<=0;
            imm_i_out<=0; imm_s_out<=0; imm_b_out<=0;
            rs1_out<=0; rs2_out<=0; rd_out<=0;
            funct3_out<=0; opcode_out<=0;
            aluControl_out<=0; aluSource_out<=0;
            branch_out<=0; memRead_out<=0; memWrite_out<=0; memToReg_out<=0; regWrite_out<=0;
        end else begin
            pc_out<=pc_in; regData1_out<=regData1_in; regData2_out<=regData2_in;
            imm_i_out<=imm_i_in; imm_s_out<=imm_s_in; imm_b_out<=imm_b_in;
            rs1_out<=rs1_in; rs2_out<=rs2_in; rd_out<=rd_in;
            funct3_out<=funct3_in; opcode_out<=opcode_in;
            aluControl_out<=aluControl_in; aluSource_out<=aluSource_in;
            branch_out<=branch_in; memRead_out<=memRead_in; memWrite_out<=memWrite_in;
            memToReg_out<=memToReg_in; regWrite_out<=regWrite_in;
        end
    end
endmodule

