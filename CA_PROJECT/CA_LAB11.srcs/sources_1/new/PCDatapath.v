`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/11/2026 01:54:24 PM
// Design Name: 
// Module Name: PCDatapath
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


module PCDatapath(
    input clk,
    input rst,
    input PCSrc,          // 0 = go to PC+4, 1 = take the branch
    input [31:0] instruction,    // current instruction (immGen reads the branch offset from it)
 
    output [31:0] PC,             // current address
    output [31:0] PCPlus4,        // PC + 4
    output [31:0] branchTarget,   // PC + (imm << 1)
    output [31:0] nextPC,         // address the PC will load on the next clock edge
    output [31:0] imm             // immediate produced by immGen
    );
    
    ProgramCounter pc (.clk(clk), .rst(rst), .nextPC(nextPC), .PC(PC));
    pcAdder add4 (.PC(PC), .PCPlus4(PCPlus4));
    immGen ig (.instruction(instruction), .imm(imm));
    branchAdder badd (.PC(PC), .imm(imm), .branchTarget(branchTarget));
    mux2 pcMux (.a(PCPlus4), .b(branchTarget), .sel(PCSrc), .y(nextPC));
endmodule
