interface adder_if #(
    parameter int WIDTH = 8
) (
    input logic clk
);
    logic             rst_n;
    logic             valid_in;
    logic [WIDTH-1:0] a;
    logic [WIDTH-1:0] b;
    logic             valid_out;
    logic [WIDTH:0]   sum;
endinterface
