`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/11/2026 01:21:46 PM
// Design Name: 
// Module Name: ProgramCounter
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

module branchAdder(
    input  [31:0] PC,
    input  [31:0] imm,            
    output [31:0] branchTarget
    );

    assign branchTarget = PC + (imm << 1);  // (the shift is needed because immGen gives us the offset divided by 2)

endmodule