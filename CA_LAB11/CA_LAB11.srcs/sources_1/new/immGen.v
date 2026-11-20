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
            7'b0010011,7'b0000011: imm = {{20{instruction[31]}}, instruction[31:20]};

            // S type: 
            7'b0100011: imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};

            // B type:
            7'b1100011:imm = {{20{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8]};
            
            // Anything else:
            default:
                imm = 32'd0;
        endcase
    end

endmodule