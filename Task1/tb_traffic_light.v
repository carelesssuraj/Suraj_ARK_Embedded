
`timescale 1ns/1ps

module tb_traffic_light;

    reg clk;
    reg reset;

    wire [2:0] main;
    wire [2:0] side;

    integer checks = 0;
    integer errors = 0;
    integer cycle;

    traffic_light dut (
        .clk(clk),
        .reset(reset),
        .main(main),
        .side(side)
    );

    // Clock generation: period = 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Verify state, timer and light outputs
    task check_state;
        input [1:0] expected_state;
        input [2:0] expected_timer;
        input [2:0] expected_main;
        input [2:0] expected_side;

        begin
            checks = checks + 1;

            if (dut.state !== expected_state ||
                dut.timer !== expected_timer ||
                main !== expected_main ||
                side !== expected_side) begin

                errors = errors + 1;
                $display("FAIL at %0t ns", $time);
            end
        end
    endtask

    // Safety check at every falling clock edge
    always @(negedge clk) begin
        if (main === 3'b001 && side === 3'b001) begin
            errors = errors + 1;
            $display("FAIL: Both roads are green!");
        end
    end

    initial begin

        $dumpfile("traffic_light.vcd");
        $dumpvars(0, tb_traffic_light);

        // Initial reset
        reset = 1;
        #2;
        check_state(0, 0, 3'b001, 3'b100);

        @(negedge clk);
        reset = 0;

        // Verify two complete traffic light cycles
        for (cycle = 0; cycle < 28; cycle = cycle + 1) begin

            case (cycle % 14)

                0, 1, 2, 3, 4:
                    check_state(0, cycle % 14,
                                3'b001, 3'b100);

                5, 6:
                    check_state(1, (cycle % 14) - 5,
                                3'b010, 3'b100);

                7, 8, 9, 10, 11:
                    check_state(2, (cycle % 14) - 7,
                                3'b100, 3'b001);

                12, 13:
                    check_state(3, (cycle % 14) - 12,
                                3'b100, 3'b010);

            endcase

            @(negedge clk);
        end

        // Verify return to initial state
        check_state(0, 0, 3'b001, 3'b100);

        // Advance to Side Green
        repeat (7) @(negedge clk);
        check_state(2, 0, 3'b100, 3'b001);

        // Test reset during operation
        #2;
        reset = 1;
        #1;
        check_state(0, 0, 3'b001, 3'b100);

        $display("-----------------------------");
        $display("Total checks : %0d", checks);
        $display("Total errors : %0d", errors);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TEST FAILED");

        $display("-----------------------------");

        $finish;
    end

endmodule
