`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/30/2026 02:13:27 PM
// Design Name: 
// Module Name: ALU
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


module ALU(
    input  [31:0] A,   // Operand A
    input [31:0] B,    // Operand B
    input  [3:0]  ALUControl,   // Selects which operation to perform
    output reg [31:0] ALUResult, // Result of the ALU
    output Zero,           // high when the result is 0
    output Less           // high when A < B (signed), used by BLT
    );
    
     always @(*) begin        //Used for combinational logic (creates its own sensitivity list)
        case (ALUControl)
            4'b0000: ALUResult = A & B;     // AND
            4'b0001: ALUResult = A | B;     // OR
            4'b0010: ALUResult = A + B;     // ADD
            4'b0011: ALUResult = A ^ B;     // XOR
            4'b0100: ALUResult =  A << B[4:0];  // SLL: shift A left by B[4:0] bits
            4'b0101: ALUResult = A >> B[4:0];  // SRL: shift A right by B[4:0] bits
            4'b0110: ALUResult = A - B;  // SUB
            4'b0111: ALUResult = A - B;      // BEQ: subtract, Zero = 1 if A == B
            default: ALUResult = 32'b0;     // unused codes output 0
        endcase
    end
    assign Zero = (ALUResult == 32'b0);  // Zero flag: high when every bit of the result is 0
    
    // Signed "less than" using the N and V flags (the subtract-and-check-flags method).
    // Always work out A - B (separately, so it is valid whatever ALUControl is).
    wire [31:0] diff = A - B;

    // N flag = sign bit of the subtraction result (1 = looks negative)
    wire N = diff[31];

    // V flag = overflow. Subtracting overflows only when A and B have
    //         different signs and the result's sign is different from A's sign.
    wire V = (A[31] != B[31]) && (A[31] != diff[31]);

    // if there was no overflow the sign bit N is correct.
    // If there was overflow, N is flipped, so V flips it back
    assign Less = N ^ V; //Less = N xor V

endmodule