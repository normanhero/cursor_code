module counter #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst_n,  // 异步复位，低有效
    input  wire             en,     // 使能
    output reg  [WIDTH-1:0] count
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        count <= {WIDTH{1'b0}};
    else if (en)
        count <= count + 1'b1;
end

endmodule
