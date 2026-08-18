module radix8_multiplier #(
    parameter A_WIDTH = 16,
    parameter B_WIDTH = 16,
    parameter P_WIDTH = 32
)(
    input clk,
    input signed [A_WIDTH-1:0] a,
    input signed [B_WIDTH-1:0] b,
    output reg signed [P_WIDTH-1:0] p
);

always @(posedge clk) begin
    p <= a * b;
end

endmodule