`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:41:45 AM
// Design Name: 
// Module Name: data_memory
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


module data_memory(
    input clk,
    input memWrite,
    input [2:0] funct3,
    input [31:0] addr,
    input [31:0] writeData,
    output reg [31:0] readData
);
    reg [7:0] mem [0:127];
    wire [6:0] base;
    wire [1:0] byteOffset;
    assign base = {addr[6:2], 2'b00};
    assign byteOffset = addr[1:0];

    reg [31:0] wordData;
    always @(*) begin
        wordData = {mem[base+3], mem[base+2], mem[base+1], mem[base]};
        case (funct3)
            3'b000: begin
                case (byteOffset)
                    2'b00: readData = {{24{wordData[7]}},  wordData[7:0]};
                    2'b01: readData = {{24{wordData[15]}}, wordData[15:8]};
                    2'b10: readData = {{24{wordData[23]}}, wordData[23:16]};
                    2'b11: readData = {{24{wordData[31]}}, wordData[31:24]};
                endcase
            end
            3'b001: begin
                if (byteOffset[1]==1'b0)
                    readData = {{16{wordData[15]}}, wordData[15:0]};
                else
                    readData = {{16{wordData[31]}}, wordData[31:16]};
            end
            3'b010: readData = wordData;
            3'b100: begin
                case (byteOffset)
                    2'b00: readData = {24'b0, wordData[7:0]};
                    2'b01: readData = {24'b0, wordData[15:8]};
                    2'b10: readData = {24'b0, wordData[23:16]};
                    2'b11: readData = {24'b0, wordData[31:24]};
                endcase
            end
            3'b101: begin
                if (byteOffset[1]==1'b0)
                    readData = {16'b0, wordData[15:0]};
                else
                    readData = {16'b0, wordData[31:16]};
            end
            default: readData = wordData;
        endcase
    end

    always @(posedge clk) begin
        if (memWrite) begin
            case (funct3)
                3'b000: begin
                    case (byteOffset)
                        2'b00: mem[base]   <= writeData[7:0];
                        2'b01: mem[base+1] <= writeData[7:0];
                        2'b10: mem[base+2] <= writeData[7:0];
                        2'b11: mem[base+3] <= writeData[7:0];
                    endcase
                end
                3'b001: begin
                    if (byteOffset[1]==1'b0) begin
                        mem[base]   <= writeData[7:0];
                        mem[base+1] <= writeData[15:8];
                    end else begin
                        mem[base+2] <= writeData[7:0];
                        mem[base+3] <= writeData[15:8];
                    end
                end
                3'b010: begin
                    mem[base]   <= writeData[7:0];
                    mem[base+1] <= writeData[15:8];
                    mem[base+2] <= writeData[23:16];
                    mem[base+3] <= writeData[31:24];
                end
            endcase
        end
    end

    integer i;
    initial begin
        for (i = 0; i < 128; i = i + 1)
            mem[i] = 8'h00;
    end
endmodule


