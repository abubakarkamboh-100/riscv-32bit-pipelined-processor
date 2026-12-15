`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:54:59 AM
// Design Name: 
// Module Name: register_file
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


module register_file(
    input clk,
    input [4:0] readAddr1,
    input [4:0] readAddr2,
    input [4:0] writeAddr,
    input [31:0] writeData,
    input regWrite,
    output [31:0] readData1,
    output [31:0] readData2
);
    reg [31:0] mem [0:31];
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            mem[i] = i;
    end
    wire writeEn = regWrite && (writeAddr != 5'b0);
    assign readData1 = (readAddr1 == 5'b0) ? 32'b0 :
                       (writeEn && writeAddr == readAddr1) ? writeData : mem[readAddr1];
    assign readData2 = (readAddr2 == 5'b0) ? 32'b0 :
                       (writeEn && writeAddr == readAddr2) ? writeData : mem[readAddr2];
    always @(posedge clk) begin
        if (writeEn)
            mem[writeAddr] <= writeData;
    end
endmodule


