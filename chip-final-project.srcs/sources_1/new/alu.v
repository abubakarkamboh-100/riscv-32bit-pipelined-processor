`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:37:54 AM
// Design Name: 
// Module Name: alu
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


module alu(
    input [31:0] source1,
    input [31:0] source2,
    input [4:0] aluControl,
    output reg [31:0] result
    );
    always @(*) begin
    case (aluControl)

      5'b00000 : result = source1 + source2;
      5'b00001 : result = source1 - source2;
      5'b00010 : result = source1 ^ source2;
      5'b00011 : result = source1 | source2;
      5'b00100 : result = source1 & source2;
      5'b00101 : result = source1 << source2[4:0];
      5'b00110 : result = source1 >> source2[4:0];

      5'b01010 : result = source1 + source2;
      5'b01011 : result = source1 ^ source2;
      5'b01100 : result = source1 | source2;
      5'b01101 : result = source1 & source2;
      5'b01110 : result = source1 << source2[4:0];
      5'b01111 : result = source1 >> source2[4:0];

      default   : result = 32'b0;
    endcase
    end
    
endmodule

