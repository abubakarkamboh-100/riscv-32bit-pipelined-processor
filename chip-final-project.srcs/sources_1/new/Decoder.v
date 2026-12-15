`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:43:14 AM
// Design Name: 
// Module Name: Decoder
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


module Decoder(
    input [6:0] opcode,
    input [6:0] funct7,
    input [2:0] funct3,
    output reg [4:0] aluControl,
    output reg [1:0] aluSource,
    output reg branch,
    output reg memRead,
    output reg memWrite,
    output reg memToReg,
    output reg regWrite
    );
    always @(*) begin

    aluControl = 5'b00000;
    aluSource  = 2'b00;
    branch     = 1'b0;
    memRead    = 1'b0;
    memWrite   = 1'b0;
    memToReg   = 1'b0;
    regWrite   = 1'b0;

   if (opcode==7'b0110011)begin
       aluSource=2'b00;
       regWrite = 1'b1;
       if(funct3==3'b000 && funct7==7'b0000000)
       aluControl=5'b00000;
       else if(funct3==3'b000 && funct7==7'b0100000)
       aluControl=5'b00001;
       else if (funct3==3'b100 && funct7==7'b0000000)
       aluControl=5'b00010;
       else if (funct3==3'b110 && funct7==7'b0000000)
       aluControl=5'b00011;
       else if (funct3==3'b111 && funct7==7'b0000000)
       aluControl=5'b00100;
       else if (funct3==3'b001 && funct7==7'b0000000)
       aluControl=5'b00101;
       else if (funct3==3'b101 && funct7==7'b0000000)
       aluControl=5'b00110;
       end

     else if (opcode==7'b0010011)begin
       aluSource=2'b01;
       regWrite = 1'b1;
       if(funct3==3'b000)
       aluControl=5'b01010;
       else if(funct3==3'b100)
       aluControl=5'b01011;
       else if(funct3==3'b110)
       aluControl=5'b01100;
       else if(funct3==3'b111)
       aluControl=5'b01101;
       else if(funct3==3'b001)
       aluControl=5'b01110;
       else if(funct3==3'b101 && funct7==7'b0000000)
       aluControl=5'b01111;
       end

    else if (opcode==7'b1100011)begin
       aluSource=2'b00;
       branch=1'b1;
       aluControl=5'b00001;
       end

    else if (opcode==7'b0000011)begin
       aluSource=2'b01;
       aluControl=5'b00000;
       memRead=1'b1;
       memToReg=1'b1;
       regWrite=1'b1;
       end

    else if (opcode==7'b0100011)begin
       aluSource=2'b10;
       aluControl=5'b00000;
       memWrite=1'b1;
       end
    end
endmodule


