`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 11:28:02 AM
// Design Name: 
// Module Name: Task1_tb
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


module Task1_tb();
    reg clk = 0;
    reg rst = 1;             // start with reset ON so the PC begins at 0
    reg PCSrc = 0;           // 0 = normal (PC + 4), 1 = take the branch
    reg [31:0] instruction = 0;   // the instruction immGen reads the immediate from

    wire [31:0] PC, PCPlus4, branchTarget, nextPC, imm;

    PCDatapath dut (.clk(clk), .rst(rst), .PCSrc(PCSrc), .instruction(instruction),
                    .PC(PC), .PCPlus4(PCPlus4), .branchTarget(branchTarget),
                    .nextPC(nextPC), .imm(imm));

    always #5 clk = ~clk;      

    initial begin

        // Test 1: PC increments by 4 when PCSrc = 0
        instruction = 32'h00500093;     // Instruction: addi x1,x0,5
        PCSrc = 0;                    // no branching, so the PC = PC + 4
        #12 
        rst = 0;                    // release reset
        repeat (4) @(posedge clk);      // PC goes 0 -> 4 -> 8 -> 12 -> 16

        // Test 2: PC jumps to the branch target when PCSrc = 1 ----
        @(negedge clk);
        instruction = 32'h00208863;     // beq with offset +16
        PCSrc = 1;                      // next PC = 16 + 16 = 32

        @(negedge clk);
        instruction = 32'hFE208CE3;     // beq with offset -8
                                        // next PC = 32 - 8 = 24

        @(negedge clk);
        PCSrc = 0;                      // back to normal: 24 -> 28

        // Test 3: immediate generation (PCSrc = 0)
        @(negedge clk);
        instruction = 32'h00500093;     // addi x1,x0,5      imm = 5
        #10 instruction = 32'hFFF00113; // addi x2,x0,-1     imm = -1  (0xFFFFFFFF)
        #10 instruction = 32'hFF80A183; // lw x3,-8(x1)      imm = -8  (0xFFFFFFF8)
        #10 instruction = 32'h0050A623; // sw x5,12(x1)      imm = 12
        #10 instruction = 32'hFE50AE23; // sw x5,-4(x1)      imm = -4  (0xFFFFFFFC)
        #10 instruction = 32'h00208863; // beq +16           imm = 8   (offset / 2)
        #10 instruction = 32'hFE208CE3; // beq -8            imm = -4  (offset / 2)
        #10;

        $finish;
    end

endmodule

