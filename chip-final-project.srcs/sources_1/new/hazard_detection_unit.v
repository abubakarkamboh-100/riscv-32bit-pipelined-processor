`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:47:01 AM
// Design Name: 
// Module Name: hazard_detection_unit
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


module hazard_detection_unit(
    input [6:0] opcode_ID,
    input [4:0] rs1_ID,
    input [4:0] rs2_ID,

    input [6:0] opcode_EX,
    input [4:0] rs1_EX,
    input [4:0] rs2_EX,
    input memRead_EX,
    input [4:0] rd_EX,

    input regWrite_MEM,
    input [4:0] rd_MEM,

    input regWrite_WB,
    input [4:0] rd_WB,

    output reg stall,
    output reg [1:0] forwardA,
    output reg [1:0] forwardB
    );

    reg usesRs1_ID, usesRs2_ID;
    always @(*) begin
        case (opcode_ID)
            7'b0110011: begin usesRs1_ID=1'b1; usesRs2_ID=1'b1; end
            7'b0010011: begin usesRs1_ID=1'b1; usesRs2_ID=1'b0; end
            7'b0000011: begin usesRs1_ID=1'b1; usesRs2_ID=1'b0; end
            7'b0100011: begin usesRs1_ID=1'b1; usesRs2_ID=1'b1; end
            7'b1100011: begin usesRs1_ID=1'b1; usesRs2_ID=1'b1; end
            default:    begin usesRs1_ID=1'b0; usesRs2_ID=1'b0; end
        endcase
    end

    reg usesRs1_EX, usesRs2_EX;
    always @(*) begin
        case (opcode_EX)
            7'b0110011: begin usesRs1_EX=1'b1; usesRs2_EX=1'b1; end
            7'b0010011: begin usesRs1_EX=1'b1; usesRs2_EX=1'b0; end
            7'b0000011: begin usesRs1_EX=1'b1; usesRs2_EX=1'b0; end
            7'b0100011: begin usesRs1_EX=1'b1; usesRs2_EX=1'b1; end
            7'b1100011: begin usesRs1_EX=1'b1; usesRs2_EX=1'b1; end
            default:    begin usesRs1_EX=1'b0; usesRs2_EX=1'b0; end
        endcase
    end

    always @(*) begin
        stall = memRead_EX && (rd_EX!=5'b0) &&
                ( (usesRs1_ID && rd_EX==rs1_ID) || (usesRs2_ID && rd_EX==rs2_ID) );
    end

    always @(*) begin
        if (usesRs1_EX && regWrite_MEM && rd_MEM!=5'b0 && rd_MEM==rs1_EX)
            forwardA = 2'b01;
        else if (usesRs1_EX && regWrite_WB && rd_WB!=5'b0 && rd_WB==rs1_EX)
            forwardA = 2'b10;
        else
            forwardA = 2'b00;
    end

    always @(*) begin
        if (usesRs2_EX && regWrite_MEM && rd_MEM!=5'b0 && rd_MEM==rs2_EX)
            forwardB = 2'b01;
        else if (usesRs2_EX && regWrite_WB && rd_WB!=5'b0 && rd_WB==rs2_EX)
            forwardB = 2'b10;
        else
            forwardB = 2'b00;
    end

endmodule

