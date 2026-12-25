
`timescale 1ns/1ps

module tb_full_adder;

    reg a, b, cin;
    wire sum, cout;

    integer i;
    reg [1:0] expected;

    full_adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin

        $dumpfile("full_adder.vcd");
        $dumpvars(0, tb_full_adder);

        $display("A B Cin | Sum Cout");

        for (i = 0; i < 8; i = i + 1) begin

            {a, b, cin} = i[2:0];

            #10;

            expected = {1'b0, a} +
                       {1'b0, b} +
                       {1'b0, cin};

            $display("%b %b  %b  |  %b    %b",
                     a, b, cin, sum, cout);

            if ({cout, sum} !== expected)
                $fatal(1, "Test failed!");

        end

        $display("All 8 tests passed!");
        $finish;

    end

endmodule
