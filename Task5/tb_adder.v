`timescale 1ns/1ps

module tb_adder;

    reg [7:0] a, b;
    reg cin;

    wire [7:0] sum;
    wire cout;

    reg [8:0] expected;
    integer i;
    integer passed = 0;

    ripple_carry_adder dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    task check;
        input [7:0] x, y;
        input carry_in;

        begin
            a = x;
            b = y;
            cin = carry_in;

            #10;

            expected = {1'b0, a} +
                       {1'b0, b} +
                       {8'b0, cin};

            if ({cout, sum} !== expected)
                $fatal(1,
                    "FAIL: A=%d B=%d Cin=%b",
                    a, b, cin);

            passed = passed + 1;

            $display(
                "PASS: A=%d B=%d Cin=%b Sum=%d Cout=%b",
                a, b, cin, sum, cout);
        end
    endtask

    initial begin

        $dumpfile("adder.vcd");
        $dumpvars(0, tb_adder);

        $display("DIRECTED TESTS");

        check(0,   0,   0);
        check(5,   3,   0);
        check(100, 50,  0);
        check(15,  1,   0);
        check(255, 1,   0);
        check(255, 255, 0);
        check(0,   0,   1);
        check(255, 0,   1);
        check(255, 255, 1);

        $display("RANDOM TESTS");

        for (i = 0; i < 100; i = i + 1)
            check($urandom_range(255, 0),
                  $urandom_range(255, 0),
                  $urandom_range(1, 0));

        $display("Total tests passed: %0d", passed);

        $finish;

    end

endmodule