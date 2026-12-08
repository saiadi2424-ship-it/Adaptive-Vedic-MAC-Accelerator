`timescale 1ns / 1ps

module tb_vedic_8x8;

    reg  [7:0] A;
    reg  [7:0] B;
    wire [15:0] P;

    integer i, j;
    integer expected;
    integer error_count;

    // Instantiate DUT
    vedic_8x8 dut(
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin

        // Initialize
        A = 0;
        B = 0;
        expected = 0;
        error_count = 0;

        $display("========================================");
        $display("8x8 VEDIC MULTIPLIER TEST");
        $display("========================================");

        // Important test cases
        A = 8'd0;   B = 8'd0;   #10;
        if (P !== 16'd0) error_count = error_count + 1;

        A = 8'd5;   B = 8'd3;   #10;
        if (P !== 16'd15) error_count = error_count + 1;

        A = 8'd15;  B = 8'd15;  #10;
        if (P !== 16'd225) error_count = error_count + 1;

        A = 8'd255; B = 8'd255; #10;
        if (P !== 16'd65025) error_count = error_count + 1;

        A = 8'd128; B = 8'd2;   #10;
        if (P !== 16'd256) error_count = error_count + 1;

        A = 8'd100; B = 8'd50;  #10;
        if (P !== 16'd5000) error_count = error_count + 1;

        $display("========================================");

        if (error_count == 0)
            $display("ALL TEST CASES PASSED!");
        else
            $display("ERRORS FOUND = %0d", error_count);

        $display("========================================");

        #10;
        $finish;

    end

endmodule