// Task 01: simulated digital controller (synthetic practice project)
`timescale 1ns/1ns
module controller (
    input  wire clk,      // state changes on rising edge
    input  wire reset,    // synchronous, active high
    input  wire enable,   // active high
    input  wire input_a,
    input  wire input_b,
    output reg  out
);
    always @(posedge clk) begin
        if (reset)
            out <= 1'b0;
        else
            out <= enable & input_a & input_b;
    end
endmodule
