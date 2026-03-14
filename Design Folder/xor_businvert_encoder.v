module xor_businvert_encoder #(
    parameter WIDTH = 9
)(
    input clk,
    input rst,
    input [WIDTH-1:0] data_in,

    output reg [WIDTH:0] encoded_data
);

localparam THRESH = WIDTH >> 1;
reg [WIDTH-1:0] prev_data;
wire [WIDTH-1:0] xor_data;

integer i;
reg [3:0] ones_count;

assign xor_data = data_in ^ prev_data;

always @(*) begin
    ones_count = 0;
    for(i = 0; i < WIDTH; i = i + 1)
        ones_count = ones_count + xor_data[i];
end


always @(posedge clk or posedge rst)
begin
    if(rst)
    begin
        prev_data <= 0;
        encoded_data <= 0;
    end
    else
    begin
        if(ones_count > THRESH)
        begin
            encoded_data <= {1'b1, ~xor_data};
        end
        else
        begin
            encoded_data <= {1'b0, xor_data};
        end

        prev_data = data_in;
    end
end

endmodule
