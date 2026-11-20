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

    // Instruction and its fields
    wire [31:0] instruction;
    wire [6:0]  opcode = instruction[6:0];
    wire [4:0]  rd = instruction[11:7];
    wire [2:0]  funct3 = instruction[14:12];
    wire [4:0]  rs1 = instruction[19:15];
    wire [4:0]  rs2 = instruction[24:20];
    wire [6:0]  funct7 = instruction[31:25];

    // Control signals
    wire RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch;
    wire [1:0] ALUOp;
    wire [3:0] ALUCtrl;

    // Data signals
    wire [31:0] ReadData1, ReadData2;   // from register file
    wire [31:0] imm;                    // from immGen
    wire [31:0] ALUInputB;              // second ALU input (register or immediate)
    wire [31:0] ALUResult;
    wire Zero;
    wire [31:0] MemReadData;            // data coming back from memory/IO
    wire [31:0] WriteBackData;          // data written into the register file
    
     
    // 1. Program counter:
    ProgramCounter pc (.clk(clk), .rst(rst), .nextPC(nextPC), .PC(PC));
    pcAdder add4 (.PC(PC), .PCPlus4(PCPlus4));
    branchAdder badd (.PC(PC), .imm(imm), .branchTarget(branchTarget));

    // take the branch only if it is a BEQ AND the two registers were equal
    assign PCSrc = Branch & Zero;
    mux2 pcMux (.a(PCPlus4), .b(branchTarget), .sel(PCSrc), .y(nextPC));

    
    // 2. Instruction memory: 
    instructionMemory imem (.instAddress(PC), .instruction(instruction));

    // 3. Control unit:
    MainControl mainCtrl (.opcode(opcode),.RegWrite(RegWrite), .ALUSrc(ALUSrc), 
            .MemRead(MemRead),.MemWrite(MemWrite), .MemtoReg(MemtoReg), .Branch(Branch),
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
    mux2 aluSrcMux (.a(ReadData2), .b(imm), .sel(ALUSrc), .y(ALUInputB));

    ALU alu (.A(ReadData1), .B(ALUInputB),.ALUControl(ALUCtrl),
    .ALUResult(ALUResult), .Zero(Zero) );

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
    mux2 memToRegMux (.a(ALUResult), .b(MemReadData), .sel(MemtoReg), .y(WriteBackData));
    
endmodule
