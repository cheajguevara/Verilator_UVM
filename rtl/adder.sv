module adder #(
    parameter int WIDTH = 8
) (
    input  logic             clk,
    input  logic             rst_n,
    input  logic             valid_in,
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    output logic             valid_out,
    output logic [WIDTH:0]   sum
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
            sum       <= '0;
        end else begin
            valid_out <= valid_in;
            if (valid_in) begin
                sum <= {1'b0, a} + {1'b0, b};
            end
        end
    end

endmodule
