module parameterized_counter #(
    parameter WIDTH     = 4,
    parameter MAX_COUNT = 5
)(
    input  wire             clk,
    input  wire             rstn,
    input  wire             en,
    output reg [WIDTH-1:0]  count
);

    always @(posedge clk) begin
        if (!rstn) begin
            count <= 'd0;
        end
        else if (en) begin
            // Normal counting and wrap-around
            if (count >= MAX_COUNT)
                count <= 'd0;
            else
                count <= count + 1'b1;
        end
    end

endmodule