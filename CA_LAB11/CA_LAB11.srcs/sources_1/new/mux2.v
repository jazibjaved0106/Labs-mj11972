`timescale 1ns / 1ps
// mux2: a 2-to-1 switch for 32-bit values.
// sel = 0 = output a,   sel = 1 = output b
module mux2(
    input [31:0] a,
    input [31:0] b,
    input sel,
    output [31:0] y
    );

    assign y = sel ? b : a;

endmodule