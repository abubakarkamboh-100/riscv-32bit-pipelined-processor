`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:39:48 AM
// Design Name: 
// Module Name: branch_unit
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


module branch_unit(
    input branch,
    input [2:0] funct3,
    input [31:0] aluResult,
    output reg branch_taken
    );
    always @(*) begin
        branch_taken = 1'b0;
        if (branch) begin
            case (funct3)
                3'b000: branch_taken = (aluResult == 32'b0);
                3'b001: branch_taken = (aluResult != 32'b0);
                3'b100: branch_taken = aluResult[31];
                3'b101: branch_taken = ~aluResult[31];
                default: branch_taken = 1'b0;
            endcase
        end
    end
endmodule

