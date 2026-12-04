`timescale 1ns / 1ps
// immGen: pulls the constant out of an instruction and sign-extends it to 32 bits.
module immGen(
    input [31:0] instruction,
    output reg [31:0] imm
    );

    wire [6:0] opcode = instruction[6:0];

    always @(*) begin
        case (opcode)

            // I type:   
            // ADDI/ANDI/..., loads, and JALR
            7'b0010011,7'b0000011,7'b1100111: imm = {{20{instruction[31]}}, instruction[31:20]};

            // S type: 
            7'b0100011: imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

            // B type:
            7'b1100011:imm = {{20{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8]};
            
            // U-type: LUI (NEW). The constant is the top 20 bits [31:12].
            // It goes in the TOP of the result and the bottom 12 bits are zeros.
            7'b0110111: imm = {instruction[31:12], 12'b0};
            
            // J-type: JAL (NEW). 
            // We build imm[20:1] (the bottom bit is always 0, so it is left out).
            // branchAdder shifts left by 1 to put that bit back, so it also works as the jump adder.
            7'b1101111: imm = {{12{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21]};
            
            // Anything else:
            default:
                imm = 32'd0;
        endcase
    end

endmodule