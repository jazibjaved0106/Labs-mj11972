`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 12:41:01 PM
// Design Name: 
// Module Name: TopLevelProcessor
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


module TopLevelProcessor(
    input clk,
    input rst,
    input [15:0] switches, // board switches (read with LW from address 768+)
    output [15:0] leds     // board LEDs (write with SW to address 512+)
    );
    
    // Wires (signals that connect the modules):
    
    // Program counter side
    wire [31:0] PC, PCPlus4, branchTarget, nextPC;
    wire PCSrc;
    wire [31:0] pcNext;                 // next PC before the JALR choice
    wire BranchTaken;                // from BranchControl (BEQ / BLT)

    // Instruction and its fields
    wire [31:0] instruction;
    wire [6:0]  opcode = instruction[6:0];
    wire [4:0]  rd = instruction[11:7];
    wire [2:0]  funct3 = instruction[14:12];
    wire [4:0]  rs1 = instruction[19:15];
    wire [4:0]  rs2 = instruction[24:20];
    wire [6:0]  funct7 = instruction[31:25];

    // Control signals
    wire RegWrite, ALUSrc, ALUSrcA, MemRead, MemWrite, MemtoReg, Branch, Jump, JumpReg;
    wire [1:0] ALUOp;
    wire [3:0] ALUCtrl;

    // Data signals
    wire [31:0] ReadData1, ReadData2;   // from register file
    wire [31:0] imm;                    // from immGen
    wire [31:0] ALUInputA;              // first ALU input (register 1, or 0 for LUI)
    wire [31:0] ALUInputB;              // second ALU input (register or immediate)
    wire [31:0] ALUResult;
    wire Zero, Less;
    wire [31:0] MemReadData;            // data coming back from memory/IO
    wire [31:0] MemOrALU;               // middle wire between the two write-back muxes:
                                        // holds the ALU result OR the data loaded from memory
    wire [31:0] WriteBackData;          // data written into the register file
    
     
    // 1. Program counter:
    ProgramCounter pc (.clk(clk), .rst(rst), .nextPC(nextPC), .PC(PC));
    pcAdder add4 (.PC(PC), .PCPlus4(PCPlus4));
    branchAdder badd (.PC(PC), .imm(imm), .branchTarget(branchTarget));

     // BranchControl decides if the branch is taken (BEQ uses Zero, BLT uses Less)
    BranchControl branchCtrl (.Branch(Branch), .funct3(funct3),.Zero(Zero), .Less(Less),.BranchTaken(BranchTaken));
    
    // JAL always jumps, so the PC takes the branch/jump target if EITHER is true
    assign PCSrc = BranchTaken | Jump;

    mux2 pcMux (.a(PCPlus4), .b(branchTarget), .sel(PCSrc), .y(pcNext));

    
    // 2. Instruction memory: 
    instructionMemory imem (.instAddress(PC), .instruction(instruction));

    // 3. Control unit:
    MainControl mainCtrl (.opcode(opcode),.RegWrite(RegWrite), .ALUSrc(ALUSrc), .ALUSrcA(ALUSrcA),.Jump(Jump),  
             .JumpReg(JumpReg), .MemRead(MemRead),.MemWrite(MemWrite), .MemtoReg(MemtoReg), .Branch(Branch),
            .ALUOp(ALUOp) );

    ALUControl aluCtrl ( .ALUOp(ALUOp), .funct3(funct3), .funct7(funct7),
        .ALUCtrl(ALUCtrl));

    // 4. Register file:
    RegisterFile rf (.clk(clk), .rst(rst),.WriteEnable(RegWrite),.rs1(rs1), .rs2(rs2),
       .rd(rd),.WriteData(WriteBackData),.ReadData1(ReadData1), .ReadData2(ReadData2));

    // Immediate generator:
    immGen ig (.instruction(instruction), .imm(imm));

    
    // 5. ALU:
    // ALUsrc MUX:
    mux2 aluSrcAMux (.a(ReadData1), .b(32'd0), .sel(ALUSrcA), .y(ALUInputA));
    mux2 aluSrcMux (.a(ReadData2), .b(imm), .sel(ALUSrc), .y(ALUInputB));

    ALU alu (.A(ALUInputA), .B(ALUInputB),.ALUControl(ALUCtrl),
    .ALUResult(ALUResult), .Zero(Zero), .Less(Less));
    
     // JALR (used to return from a procedure): the next PC is the ALU result (rs1 + imm).
    // The lowest bit is forced to 0 because instruction addresses are always even.
    // For every other instruction (JumpReg = 0) the PC just takes pcNext (PC+4, branch or jal target).
    mux2 jalrMux (.a(pcNext), .b({ALUResult[31:1], 1'b0}), .sel(JumpReg), .y(nextPC));

    // 6. Data memory + LEDs + switches (Lab 8 memory map)
    addressDecoderTop memorySystem (
        .clk(clk), .rst(rst),
        .address(ALUResult),   //address = ALU result
        .readEnable(MemRead),
        .writeEnable(MemWrite),
        .writeData(ReadData2), //data to store = rs2
        .switches(switches),
        .readData(MemReadData),
        .leds(leds)
    );

    // 7. Write-back: ALU result (MemtoReg=0) or data from memory (MemtoReg=1)
    
    // First mux : ALU result (MemtoReg = 0) or data from memory (MemtoReg = 1).
    // Its output is called MemOrALU. It is only a wire that connects this mux to the next one.
    // Used by: normal instructions like ADD/ADDI/LUI (ALU result) and LW (memory data).
    mux2 memToRegMux (.a(ALUResult), .b(MemReadData), .sel(MemtoReg), .y(MemOrALU));
    // Second mux (new for JAL): normally just passes MemOrALU through (Jump = 0).
    // For JAL (Jump = 1) it picks PCPlus4 instead, which is the return address
    // (the address of the instruction after the jal). That is what JAL saves in rd.
    // Its output WriteBackData is the only value that goes into the register file.
    mux2 linkMux     (.a(MemOrALU),  .b(PCPlus4),     .sel(Jump),     .y(WriteBackData));
    
endmodule
