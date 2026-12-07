`timescale 1ns/1ps

module tb_top;
    import uvm_pkg::*;
    import adder_pkg::*;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    adder_if #(.WIDTH(8)) vif (clk);

    adder #(.WIDTH(8)) dut (
        .clk       (clk),
        .rst_n     (vif.rst_n),
        .valid_in  (vif.valid_in),
        .a         (vif.a),
        .b         (vif.b),
        .valid_out (vif.valid_out),
        .sum       (vif.sum)
    );

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, tb_top);
    end

    initial begin
        uvm_config_db#(virtual adder_if)::set(null, "*", "vif", vif);
        run_test("adder_test");
    end
endmodule
