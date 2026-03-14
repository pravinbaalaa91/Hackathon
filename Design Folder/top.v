module top(

input clk,
input rst,

input [7:0] d0,
input [7:0] d1,
input [7:0] d2,

output [9:0] encoded_out

);

wire [8:0] compressed_bus;

base_delta_encoder compressor (

    .clk(clk),
    .rst(rst),

    .d0(d0),
    .d1(d1),
    .d2(d2),

    .compressed_bus(compressed_bus)

);

xor_businvert_encoder #(.WIDTH(9)) toggler (

    .clk(clk),
    .rst(rst),

    .data_in(compressed_bus),

    .encoded_data(encoded_out)

);

endmodule
