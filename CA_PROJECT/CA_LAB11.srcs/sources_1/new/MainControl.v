`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/28/2026 12:42:08 PM
// Design Name: 
// Module Name: MainControl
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


module MainControl(
    input [6:0] opcode,
    output reg RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch,
    output reg JumpReg,          // 1 = JALR (jump to a register + offset, used to return)
    output reg Jump,             // 1 = JAL (always jump, and save PC+4 in rd)
    output reg ALUSrcA,          // 1 = ALU input A is forced to 0 (used by LUI)
    output reg [1:0] ALUOp
);

    
     always @(*) 
     begin
        // Starting with everthing off as Safe defaults (takes care of the dont care conditions)
        RegWrite = 0; 
        ALUSrc = 0; 
        MemRead = 0;
        MemWrite = 0; 
        MemtoReg = 0; 
        Branch = 0;
        ALUSrcA = 0;
        Jump = 0;
        JumpReg = 0;
        ALUOp = 2'b00;

        case (opcode)
            7'b0110011:        // R-type
                begin 
                RegWrite = 1; 
                ALUOp = 2'b10;     // tell ALU control to look at funct3/funct7
                end              
            7'b0010011:        // ADDI
                begin 
                RegWrite = 1; 
                ALUSrc = 1; 
                ALUOp = 2'b11;  //I typr dor just add
                end  
            7'b0000011:            // Loads( LW/LH/LB)
                begin 
                RegWrite = 1; 
                ALUSrc = 1; 
                MemRead = 1;
                MemtoReg = 1; 
                ALUOp = 2'b00;    // ALU adds register + offset (the address)
                end              
            7'b0100011:          // Stores (SW/SH/SB)
                begin 
                ALUSrc = 1; 
                MemWrite = 1; 
                ALUOp = 2'b00;       // ALU adds register + offset (the address)
                end  
            7'b1100011:          // BEQ
                begin 
                Branch = 1; 
                ALUOp = 2'b01;     // ALU subtracts to compare the two registers
                end  
            7'b0110111:          // LUI : result = 0 + (imm20 << 12)
                begin
                RegWrite = 1;
                ALUSrc = 1;        // ALU input B = the immediate
                ALUSrcA = 1;       // ALU input A = 0 (the rs1 bits of LUI are part of the constant)
                ALUOp = 2'b00;     // ALU adds: 0 + immediate
                end              
             7'b1101111:          // JAL : jump to PC + offset, rd = PC + 4
                begin
                RegWrite = 1;      // write the return address into rd
                Jump = 1;          // always take the jump
                end
             7'b1100111:          // JALR : jump to (rs1 + imm), rd = PC + 4
                begin
                RegWrite = 1;      // write the return address into rd
                ALUSrc = 1;        // ALU input B = the immediate
                ALUOp = 2'b00;     // ALU adds: rs1 + immediate = the jump target
                Jump = 1;          // also makes write-back pick PC + 4 (return address)
                JumpReg = 1;       // the PC takes the ALU result instead of the branch target
                end
            default: ;  // unknown opcode: everything stays 0
        endcase
    end

endmodule