`timescale 1ns / 1ps
// AllNewInstructions_tb: tests ALL the new instructions together on the whole processor:
//   ANDI, ORI, XORI (immediate), LUI (upper immediate), BLT (branch), JAL (jump).
// It loads one test program straight into instruction memory, runs it, then checks the registers.
// Look at "errors" (should be 0) and "passed" (should be 1) in the waveform.
module AllNewInstructions_tb;

    reg         clk = 0;
    reg         rst = 1;
    reg  [15:0] switches = 16'h0000;
    wire [15:0] leds;

    TopLevelProcessor dut (.clk(clk), .rst(rst), .switches(switches), .leds(leds));

    always #5 clk = ~clk;      // 10 ns clock

    reg [31:0] prog [0:26];    // the test program (27 instructions)
    integer i;
    integer errors = 0;
    reg     passed = 0;

    // helper function: 1 if the two values are equal, 0 if not
    function same;
        input [31:0] got;
        input [31:0] expected;
        begin
            same = (got === expected);
        end
    endfunction

    initial begin
        prog[ 0] = 32'h0F000093;   //   0: addi x1,x0,240      x1 = 0xF0

        // --- ANDI / ORI / XORI
        prog[ 1] = 32'h03C0F113;   //   4: andi x2,x1,0x3C      x2 = 0xF0 & 0x3C = 0x30
        prog[ 2] = 32'h00F0E193;   //   8: ori  x3,x1,0x0F      x3 = 0xF0 | 0x0F = 0xFF
        prog[ 3] = 32'h0FF0C213;   //  12: xori x4,x1,0xFF      x4 = 0xF0 ^ 0xFF = 0x0F
        prog[ 4] = 32'hFFF0C293;   //  16: xori x5,x1,-1        x5 = ~0xF0 = 0xFFFFFF0F (negative immediate)

        // --- LUI
        prog[ 5] = 32'h12345337;   //  20: lui  x6,0x12345      x6 = 0x12345000
        prog[ 6] = 32'h800003B7;   //  24: lui  x7,0x80000      x7 = 0x80000000 (most negative number)
        prog[ 7] = 32'h00001437;   //  28: lui  x8,0x00001      x8 = 0x00001000
        prog[ 8] = 32'hFFF40413;   //  32: addi x8,x8,-1        x8 = 0x00000FFF (lui + addi)

        // --- BLT
        prog[ 9] = 32'hFFB00493;   //  36: addi x9,x0,-5        x9 = -5
        prog[10] = 32'h00300513;   //  40: addi x10,x0,3        x10 = 3
        prog[11] = 32'h00A4C463;   //  44: blt  x9,x10,+8       -5 < 3 : TAKEN
        prog[12] = 32'h06300593;   //  48: addi x11,x0,99       SKIPPED
        prog[13] = 32'h00954463;   //  52: blt  x10,x9,+8       3 < -5 : NOT taken
        prog[14] = 32'h00100613;   //  56: addi x12,x0,1        RUNS
        prog[15] = 32'h00A3C463;   //  60: blt  x7,x10,+8       0x80000000 < 3 : TAKEN (signed compare)
        prog[16] = 32'h06300693;   //  64: addi x13,x0,99       SKIPPED

        // --- JAL
        prog[17] = 32'h00C0076F;   //  68: jal  x14,+12         jump forward to the 'addi x16' line, x14 = return address
        prog[18] = 32'h06300793;   //  72: addi x15,x0,99       SKIPPED
        prog[19] = 32'h06300793;   //  76: addi x15,x0,99       SKIPPED
        prog[20] = 32'h00000813;   //  80: addi x16,x0,0        loop counter = 0
        prog[21] = 32'h00180813;   //  84: addi x16,x16,1       loop: counter + 1
        prog[22] = 32'h00300893;   //  88: addi x17,x0,3        limit = 3
        prog[23] = 32'h01180463;   //  92: beq  x16,x17,+8      counter == 3 : leave the loop
        prog[24] = 32'hFF5FF06F;   //  96: jal  x0,-12          BACKWARD jump to the loop start
        prog[25] = 32'h00700913;   // 100: addi x18,x0,7        RUNS after the loop
        prog[26] = 32'h0000006F;   // 104: jal  x0,0            end: jump to itself forever

        #1;   // wait until instructionMemory has finished its own startup

        // copy the program into instruction memory, 4 bytes per instruction (lowest byte first)
        for (i = 0; i < 27; i = i + 1) begin
            dut.imem.memory[i*4]     = prog[i][7:0];
            dut.imem.memory[i*4 + 1] = prog[i][15:8];
            dut.imem.memory[i*4 + 2] = prog[i][23:16];
            dut.imem.memory[i*4 + 3] = prog[i][31:24];
        end

        #22 rst = 0;              // release reset
        #800;                     // plenty of time to run the whole program

        // ---- check the results (each failed check adds 1 to errors) ----

        // ANDI, ORI, XORI
        if (!same(dut.rf.regs[2],  32'h00000030)) errors = errors + 1;   // andi
        if (!same(dut.rf.regs[3],  32'h000000FF)) errors = errors + 1;   // ori
        if (!same(dut.rf.regs[4],  32'h0000000F)) errors = errors + 1;   // xori
        if (!same(dut.rf.regs[5],  32'hFFFFFF0F)) errors = errors + 1;   // xori with -1 (NOT)

        // LUI
        if (!same(dut.rf.regs[6],  32'h12345000)) errors = errors + 1;   // lui
        if (!same(dut.rf.regs[7],  32'h80000000)) errors = errors + 1;   // lui, only the top bit
        if (!same(dut.rf.regs[8],  32'h00000FFF)) errors = errors + 1;   // lui + addi

        // BLT
        if (!same(dut.rf.regs[11], 32'd0))        errors = errors + 1;   // skipped: -5 < 3 was taken
        if (!same(dut.rf.regs[12], 32'd1))        errors = errors + 1;   // ran: 3 < -5 was NOT taken
        if (!same(dut.rf.regs[13], 32'd0))        errors = errors + 1;   // skipped: most negative < 3 was taken

        // JAL
        if (!same(dut.rf.regs[14], 32'd72))       errors = errors + 1;   // return address = jal address (68) + 4
        if (!same(dut.rf.regs[15], 32'd0))        errors = errors + 1;   // skipped by the forward jump
        if (!same(dut.rf.regs[16], 32'd3))        errors = errors + 1;   // backward jump looped exactly 3 times
        if (!same(dut.rf.regs[18], 32'd7))        errors = errors + 1;   // code after the loop ran
        if (!same(dut.rf.regs[0],  32'd0))        errors = errors + 1;   // jal x0 did not change x0
        if (!same(dut.PC, 32'd104))              errors = errors + 1;   // stuck in the final jal

        passed = (errors == 0);   // 1 = all tests passed
        $finish;
    end

endmodule