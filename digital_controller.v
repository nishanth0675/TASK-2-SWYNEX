// digital_controller: combinational gate with active-high reset.
// output_y = 1 only when reset=0, enable=1, input_a=1, input_b=1.
`timescale 1ns/1ps
`default_nettype none

module digital_controller (
    input  wire reset,     // active-high, forces output to 0
    input  wire enable,    // active-high
    input  wire input_a,
    input  wire input_b,
    output wire output_y
);
    assign output_y = ~reset & enable & input_a & input_b;
endmodule

`default_nettype wire
