`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/27/2026 08:34:33 PM
// Design Name: 
// Module Name: BranchControl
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


// BranchControl: decides if a branch is taken.
// Branch  = 1 when the instruction is a branch (BEQ or BLT)
// funct3  tells us which branch it is:  000 = BEQ,  100 = BLT
// Zero    = ALU result was 0   (A == B)  -> used by BEQ
// Less    = A < B (signed)               -> used by BLT
module BranchControl(
    input Branch,
    input [2:0] funct3,
    input Zero,
    input Less,
    output reg BranchTaken      // 1 = jump to the branch target
);

    always @(*) begin
        BranchTaken = 1'b0;               // default: do not branch
        if (Branch) begin
            case (funct3)
                3'b000: BranchTaken = Zero;   // BEQ: branch if equal
                3'b100: BranchTaken = Less;   // BLT: branch if less than
                default: BranchTaken = 1'b0;   // other branches not supported
            endcase
        end
    end

endmodule
