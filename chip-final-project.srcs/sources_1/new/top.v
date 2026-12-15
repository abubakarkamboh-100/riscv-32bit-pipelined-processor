`timescale 1ns / 1ps

module top(
    input clk,
    input rst
);
    wire [31:0] pc, pc_plus4_IF, pc_next, instruction_IF;
    wire pcWrite, stall_hazard, flush_branch;
    wire [31:0] branch_target;

    wire [31:0] pc_ID, pc_plus4_ID, instruction_ID;
    wire [31:0] regData1_ID, regData2_ID;
    wire [4:0] aluControl_ID;
    wire [1:0] aluSource_ID;
    wire branch_ID, memRead_ID, memWrite_ID, memToReg_ID, regWrite_ID;

    wire [31:0] pc_EX, regData1_EX, regData2_EX, imm_i_EX, imm_s_EX, imm_b_EX;
    wire [4:0] rs1_EX, rs2_EX, rd_EX;
    wire [2:0] funct3_EX;
    wire [6:0] opcode_EX;
    wire [4:0] aluControl_EX;
    wire [1:0] aluSource_EX;
    wire branch_EX, memRead_EX, memWrite_EX, memToReg_EX, regWrite_EX;
    wire [1:0] forwardA, forwardB;
    wire [31:0] aluResult_EX;
    wire branch_taken;

    wire [31:0] aluResult_MEM, writeData_MEM, memReadData_MEM;
    wire [4:0] rd_MEM;
    wire [2:0] funct3_MEM;
    wire memWrite_MEM, memToReg_MEM, regWrite_MEM;

    wire [31:0] aluResult_WB, memReadData_WB, regWriteData_WB;
    wire [4:0] rd_WB;
    wire memToReg_WB, regWrite_WB;

    assign pcWrite = flush_branch ? 1'b1 : ~stall_hazard;
    assign pc_next = flush_branch ? branch_target : pc_plus4_IF;
    assign pc_plus4_IF = pc + 4;

    instruction_fetch_unit IFU(.pc(pc), .pc_next(pc_next), .pcWrite(pcWrite), .clk(clk), .rst(rst));
    memory IMEM(.instruction_code(instruction_IF), .clk(clk), .rst(rst), .pc(pc));

    if_id_register IFID(.clk(clk), .rst(rst), .stall(stall_hazard), .flush(flush_branch),
        .pc_in(pc), .pc_plus4_in(pc_plus4_IF), .instruction_in(instruction_IF),
        .pc_out(pc_ID), .pc_plus4_out(pc_plus4_ID), .instruction_out(instruction_ID));

    wire [6:0] opcode_ID  = instruction_ID[6:0];
    wire [4:0] rd_ID      = instruction_ID[11:7];
    wire [2:0] funct3_ID  = instruction_ID[14:12];
    wire [4:0] rs1_ID     = instruction_ID[19:15];
    wire [4:0] rs2_ID     = instruction_ID[24:20];
    wire [6:0] funct7_ID  = instruction_ID[31:25];

    wire [31:0] imm_i_ID = {{20{instruction_ID[31]}}, instruction_ID[31:20]};
    wire [31:0] imm_s_ID = {{20{instruction_ID[31]}}, instruction_ID[31:25], instruction_ID[11:7]};
    wire [31:0] imm_b_ID = {{19{instruction_ID[31]}}, instruction_ID[31], instruction_ID[7],
                             instruction_ID[30:25], instruction_ID[11:8], 1'b0};

    register_file RF(.clk(clk), .readAddr1(rs1_ID), .readAddr2(rs2_ID), .writeAddr(rd_WB),
                      .writeData(regWriteData_WB), .regWrite(regWrite_WB),
                      .readData1(regData1_ID), .readData2(regData2_ID));

    Decoder DEC(.opcode(opcode_ID), .funct7(funct7_ID), .funct3(funct3_ID),
                .aluControl(aluControl_ID), .aluSource(aluSource_ID), .branch(branch_ID),
                .memRead(memRead_ID), .memWrite(memWrite_ID), .memToReg(memToReg_ID),
                .regWrite(regWrite_ID));

    hazard_detection_unit HDU(
        .opcode_ID(opcode_ID), .rs1_ID(rs1_ID), .rs2_ID(rs2_ID),
        .opcode_EX(opcode_EX), .rs1_EX(rs1_EX), .rs2_EX(rs2_EX),
        .memRead_EX(memRead_EX), .rd_EX(rd_EX),
        .regWrite_MEM(regWrite_MEM), .rd_MEM(rd_MEM),
        .regWrite_WB(regWrite_WB), .rd_WB(rd_WB),
        .stall(stall_hazard), .forwardA(forwardA), .forwardB(forwardB)
    );

    id_ex_register IDEX(.clk(clk), .rst(rst), .bubble(stall_hazard), .flush(flush_branch),
        .pc_in(pc_ID), .regData1_in(regData1_ID), .regData2_in(regData2_ID),
        .imm_i_in(imm_i_ID), .imm_s_in(imm_s_ID), .imm_b_in(imm_b_ID),
        .rs1_in(rs1_ID), .rs2_in(rs2_ID), .rd_in(rd_ID),
        .funct3_in(funct3_ID), .opcode_in(opcode_ID),
        .aluControl_in(aluControl_ID), .aluSource_in(aluSource_ID),
        .branch_in(branch_ID), .memRead_in(memRead_ID), .memWrite_in(memWrite_ID),
        .memToReg_in(memToReg_ID), .regWrite_in(regWrite_ID),
        .pc_out(pc_EX), .regData1_out(regData1_EX), .regData2_out(regData2_EX),
        .imm_i_out(imm_i_EX), .imm_s_out(imm_s_EX), .imm_b_out(imm_b_EX),
        .rs1_out(rs1_EX), .rs2_out(rs2_EX), .rd_out(rd_EX),
        .funct3_out(funct3_EX), .opcode_out(opcode_EX),
        .aluControl_out(aluControl_EX), .aluSource_out(aluSource_EX),
        .branch_out(branch_EX), .memRead_out(memRead_EX), .memWrite_out(memWrite_EX),
        .memToReg_out(memToReg_EX), .regWrite_out(regWrite_EX));

    wire [31:0] forwardedData1 = (forwardA==2'b01) ? aluResult_MEM :
                                  (forwardA==2'b10) ? regWriteData_WB :
                                  regData1_EX;
    wire [31:0] forwardedData2 = (forwardB==2'b01) ? aluResult_MEM :
                                  (forwardB==2'b10) ? regWriteData_WB :
                                  regData2_EX;

    wire [31:0] aluSrc2 = (aluSource_EX==2'b01) ? imm_i_EX :
                           (aluSource_EX==2'b10) ? imm_s_EX :
                           forwardedData2;

    alu ALU1(.result(aluResult_EX), .source1(forwardedData1), .source2(aluSrc2),
              .aluControl(aluControl_EX));

    branch_unit BU(.branch(branch_EX), .funct3(funct3_EX), .aluResult(aluResult_EX),
                    .branch_taken(branch_taken));
    assign branch_target = pc_EX + imm_b_EX;
    assign flush_branch = branch_taken;

    ex_mem_register EXMEM(.clk(clk), .rst(rst),
        .aluResult_in(aluResult_EX), .writeData_in(forwardedData2),
        .rd_in(rd_EX), .funct3_in(funct3_EX),
        .memWrite_in(memWrite_EX), .memToReg_in(memToReg_EX), .regWrite_in(regWrite_EX),
        .aluResult_out(aluResult_MEM), .writeData_out(writeData_MEM),
        .rd_out(rd_MEM), .funct3_out(funct3_MEM),
        .memWrite_out(memWrite_MEM), .memToReg_out(memToReg_MEM), .regWrite_out(regWrite_MEM));

    data_memory DMEM(.clk(clk), .memWrite(memWrite_MEM), .funct3(funct3_MEM),
                      .addr(aluResult_MEM), .writeData(writeData_MEM), .readData(memReadData_MEM));

    mem_wb_register MEMWB(.clk(clk), .rst(rst),
        .aluResult_in(aluResult_MEM), .memReadData_in(memReadData_MEM), .rd_in(rd_MEM),
        .memToReg_in(memToReg_MEM), .regWrite_in(regWrite_MEM),
        .aluResult_out(aluResult_WB), .memReadData_out(memReadData_WB), .rd_out(rd_WB),
        .memToReg_out(memToReg_WB), .regWrite_out(regWrite_WB));

    assign regWriteData_WB = memToReg_WB ? memReadData_WB : aluResult_WB;
endmodule