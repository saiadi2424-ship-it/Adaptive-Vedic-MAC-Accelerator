`timescale 1ns / 1ps

module tb_adaptive_control_fsm;

    reg clk;
    reg reset;
    reg start;
    reg [7:0] A;
    reg [7:0] B;

    wire busy;
    wire done;
    wire multiplier_enable;
    wire accumulator_enable;
    wire bypass_multiplier;
    wire [1:0] operation_mode;

    integer error_count;

    adaptive_control_fsm dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .A(A),
        .B(B),
        .busy(busy),
        .done(done),
        .multiplier_enable(multiplier_enable),
        .accumulator_enable(accumulator_enable),
        .bypass_multiplier(bypass_multiplier),
        .operation_mode(operation_mode)
    );

    always #5 clk = ~clk;

    task run_test;
        input [7:0] test_A;
        input [7:0] test_B;
        input [1:0] expected_mode;
        input expected_mult;
        input expected_acc;
        input expected_bypass;
        input [40*8:1] test_name;

        begin
            @(negedge clk);

            A = test_A;
            B = test_B;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            @(posedge clk);
            #1;

            if ((operation_mode !== expected_mode) ||
                (multiplier_enable !== expected_mult) ||
                (accumulator_enable !== expected_acc) ||
                (bypass_multiplier !== expected_bypass)) begin

                $display("FAIL: %s", test_name);
                $display(" A=%h B=%h Mode=%b Mult=%b Acc=%b Bypass=%b",
                         A, B, operation_mode,
                         multiplier_enable,
                         accumulator_enable,
                         bypass_multiplier);

                error_count = error_count + 1;
            end
            else begin
                $display("PASS: %s", test_name);
            end

            wait(done == 1'b1);
            @(negedge clk);
        end
    endtask


    initial begin

        clk = 1'b0;
        reset = 1'b1;
        start = 1'b0;
        A = 8'd0;
        B = 8'd0;
        error_count = 0;

        $display("==============================================");
        $display("       ADAPTIVE CONTROL FSM TEST");
        $display("==============================================");

        #12;
        reset = 1'b0;

        run_test(
            8'd0, 8'd25,
            2'b00, 1'b0, 1'b0, 1'b1,
            "A=0 ZERO BYPASS"
        );

        run_test(
            8'd25, 8'd0,
            2'b00, 1'b0, 1'b0, 1'b1,
            "B=0 ZERO BYPASS"
        );

        run_test(
            8'd1, 8'd25,
            2'b01, 1'b0, 1'b1, 1'b1,
            "A=1 UNITY BYPASS"
        );

        run_test(
            8'd25, 8'd1,
            2'b01, 1'b0, 1'b1, 1'b1,
            "B=1 UNITY BYPASS"
        );

        run_test(
            8'd12, 8'd7,
            2'b10, 1'b1, 1'b0, 1'b0,
            "NORMAL VEDIC MAC"
        );

        $display("==============================================");

        if (error_count == 0)
            $display("ALL ADAPTIVE FSM TESTS PASSED!");
        else
            $display("TOTAL ERRORS = %0d", error_count);

        $display("==============================================");

        $finish;

    end

endmodule