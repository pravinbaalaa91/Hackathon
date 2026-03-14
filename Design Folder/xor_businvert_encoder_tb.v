`timescale 1ns/1ps

module tb_encoder;

parameter WIDTH = 9;

reg clk;
reg rst;
reg [WIDTH-1:0] data_in;

wire [WIDTH:0] encoded_data;

wire invert;
wire [WIDTH-1:0] payload;


// DUT
xor_businvert_encoder #(.WIDTH(WIDTH)) DUT (
    .clk(clk),
    .rst(rst),
    .data_in(data_in),
    .encoded_data(encoded_data)
);


// Extract fields
assign invert  = encoded_data[WIDTH];
assign payload = encoded_data[WIDTH-1:0];


// Clock generation
always #5 clk = ~clk;


// Monitor
initial
begin
$display("TIME(ns) | INPUT | INV | PAYLOAD");
$dumpfile("wave.vcd");
$dumpvars(0, tb_encoder);
end
always @(posedge clk) begin
$display("%b | %b | %b",
         data_in,
         invert,
         payload);
end


//------------------------------------
// Stimulus
//------------------------------------

initial
begin

clk = 0;
rst = 1;
data_in = 0;

#20 rst = 0;


$display("No Toggling");

data_in = 9'b101010101; #10;
data_in = 9'b101010101; #10;
data_in = 9'b101010101; #10;

$display(" Single Bit Change");
//-----------------------------
// Case 2: Single Bit Change
//-----------------------------

data_in = 9'b000000000;#10;
data_in = 9'b000000001;#10;
data_in = 9'b000000011;#10;

$display("Maximum Toggle");
//-----------------------------
// Case 3: Maximum Toggle
//-----------------------------

data_in = 9'b000000000;#10;
data_in = 9'b111111111;
#10;
$display("Alternating Pattern");
//-----------------------------
// Case 4: Alternating Pattern
//-----------------------------

data_in = 9'b101010101;#10;
data_in = 9'b010101010;#10;
data_in = 9'b101010101;#10;

$display("Bus Invert Trigger");
//-----------------------------
// Case 5: Bus Invert Trigger
//-----------------------------

data_in = 9'b000000000;#10;
data_in = 9'b111110000;#10;

$display("All Zeros");
//-----------------------------
// Case 6: All Zeros
//-----------------------------

data_in = 9'b000000000;#10;
data_in = 9'b000000000;
#10;
$display("All Ones");
//-----$display("");------------------------
// Case 7: All Ones
//-----------------------------

data_in = 9'b111111111;#10;
data_in = 9'b111111111;#10;


//-----------------------------
// Case 8: Random Traffic
//-----------------------------

$display("------ Random Case ------");

repeat(20)
begin
    data_in = $random & 9'h1FF;#10;
end


#50
$display("------ TEST COMPLETE ------");
$finish;

end


//--------------------------------
// Waveform dump
//--------------------------------

initial
begin
$dumpfile("encoder.vcd");
$dumpvars(0,tb_encoder);
end

endmodule
