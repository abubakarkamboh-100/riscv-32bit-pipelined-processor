`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:51:15 AM
// Design Name: 
// Module Name: instruction_fetch_unit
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


module instruction_fetch_unit(
    output reg [31:0] pc,
    input [31:0] pc_next,
    input pcWrite,
    input rst,
    input clk
);
    always @(posedge clk) begin
        if(rst)
            pc<=32'b0;
        else if(pcWrite)
            pc<=pc_next;
        end
endmodule


