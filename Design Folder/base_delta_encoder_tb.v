`timescale 1ns/1ps

module tb_base_delta_encoder;

reg clk;
reg rst;

reg [7:0] d0;
reg [7:0] d1;
reg [7:0] d2;

wire [8:0] bus_out;

base_delta_encoder uut(

.clk(clk),
.rst(rst),
.d0(d0),
.d1(d1),
.d2(d2),
.compressed_bus(bus_out)

);

// Clock generation
always #5 clk = ~clk;


//--------------------------------------
// Task to apply input vectors
//--------------------------------------

task send_data;
input [7:0] a;
input [7:0] b;
input [7:0] c;
input integer delay;
begin
d0 = a;
d1 = b;
d2 = c;
#delay;
end
endtask


//--------------------------------------
// Test procedure
//--------------------------------------

initial
begin

clk = 0;
rst = 1;

d0 = 8'h00;
d1 = 8'h00;
d2 = 8'h00;

#10
rst = 0;


//--------------------------------------
// 1. Normal compression (positive delta)
//--------------------------------------

send_data(8'h32, 8'h35, 8'h38, 20); // 50,53,56


//--------------------------------------
// 2. Normal compression (negative delta)
//--------------------------------------

send_data(8'h64, 8'h62, 8'h60, 20); // 100,98,96


//--------------------------------------
// 3. Boundary case (+7)
//--------------------------------------

send_data(8'h50, 8'h57, 8'h55, 20);


//--------------------------------------
// 4. Boundary case (-8)
//--------------------------------------

send_data(8'h40, 8'h38, 8'h3C, 20);


//--------------------------------------
// 5. Just outside compression (+8)
//--------------------------------------

send_data(8'h20, 8'h28, 8'h21, 30);


//--------------------------------------
// 6. Just outside compression (-9)
//--------------------------------------

send_data(8'h40, 8'h37, 8'h41, 30);


//--------------------------------------
// 7. All equal numbers
//--------------------------------------

send_data(8'h2A, 8'h2A, 8'h2A, 20);


//--------------------------------------
// 8. Increasing pattern
//--------------------------------------

send_data(8'h10, 8'h11, 8'h12, 20);


//--------------------------------------
// 9. Decreasing pattern
//--------------------------------------

send_data(8'h30, 8'h2F, 8'h2E, 20);


//--------------------------------------
// 10. Maximum values
//--------------------------------------

send_data(8'hFF, 8'hFE, 8'hFD, 20);


//--------------------------------------
// 11. Minimum values
//--------------------------------------

send_data(8'h00, 8'h01, 8'h02, 20);


//--------------------------------------
// 12. Random pattern
//--------------------------------------

send_data(8'hA4, 8'h9F, 8'hA8, 20);

send_data(8'h7C, 8'h72, 8'h80, 30);

send_data(8'h55, 8'h5A, 8'h50, 20);


#50;

$finish;

end


//--------------------------------------
// Display output
//--------------------------------------

always @(posedge clk)
begin

$display("Time=%0t | d0=%h d1=%h d2=%h | bus_out=%h",
         $time,d0,d1,d2,bus_out);

end

endmodule
