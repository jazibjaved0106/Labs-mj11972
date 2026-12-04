`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2026 01:04:05 PM
// Design Name: 
// Module Name: FPGATop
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


module FPGATop(
    input clk,              // 100 MHz board clock
    input pbin,             // reset push button
    input [15:0] physical_sw,
    output [15:0] physical_leds
);

    wire rst_clean;
    wire slow_clk;

    debouncer rst_db (.clk(clk), .pbin(pbin), .pbout(rst_clean));

    clock_divider ticker (.clk_in(clk), .rst(rst_clean), .clk_out(slow_clk));

    TopLevelProcessor cpu (
        .clk(slow_clk),
        .rst(rst_clean),
        .switches(physical_sw),
        .leds(physical_leds)
    );

endmodule
