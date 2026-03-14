module base_delta_encoder(
input clk,
input rst,
input [7:0] d0,
input [7:0] d1,
input [7:0] d2,
output reg [8:0] compressed_bus
);

reg [1:0] state;

localparam CHECK      = 2'b00;
localparam SEND_DELTA = 2'b01;
localparam SEND_RAW2  = 2'b10;
localparam SEND_RAW3  = 2'b11;

reg signed [4:0] delta1, delta2;

always @(posedge clk or posedge rst)
begin
if(rst)
begin
state <= CHECK;
compressed_bus <= 0;
end
else
begin

case(state)

CHECK:
begin

// compute signed deltas
delta1 <= $signed(d1) - $signed(d0);
delta2 <= $signed(d2) - $signed(d0);

// check compression range
if(($signed(d1)-$signed(d0) >= -8) && ($signed(d1)-$signed(d0) <= 7) &&
   ($signed(d2)-$signed(d0) >= -8) && ($signed(d2)-$signed(d0) <= 7))
begin
compressed_bus <= {1'b1 , d0};   // send base
state <= SEND_DELTA;
end
else
begin
compressed_bus <= {1'b0 , d0};   // raw mode
state <= SEND_RAW2;
end

end


SEND_DELTA:
begin
compressed_bus <= {1'b0 , delta1[3:0] , delta2[3:0]};
state <= CHECK;
end


SEND_RAW2:
begin
compressed_bus <= {1'b0 , d1};
state <= SEND_RAW3;
end


SEND_RAW3:
begin
compressed_bus <= {1'b0 , d2};
state <= CHECK;
end

endcase

end
end

endmodule
