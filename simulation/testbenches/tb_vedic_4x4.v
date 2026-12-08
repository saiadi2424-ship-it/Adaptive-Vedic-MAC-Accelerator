`timescale 1ns / 1ps

module tb_vedic_4x4;

    reg  [3:0] A;
    reg  [3:0] B;
    wire [7:0] P;

    integer i, j;
    integer expected;
    integer error_count;

    // DUT
    vedic_4x4 dut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin

        A = 0;
        B = 0;
        expected = 0;
        error_count = 0;

        $display("========================================");
        $display("4x4 VEDIC MULTIPLIER EXHAUSTIVE TEST");
        $display("========================================");

        // Test all 16 × 16 = 256 combinations
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin

                A = i;
                B = j;

                #10;

                expected = i * j;

                if (P !== expected) begin
                    $display("FAIL: A=%0d B=%0d P=%0d Expected=%0d",
                             i, j, P, expected);

                    error_count = error_count + 1;
                end
                else begin
                    $display("PASS: A=%0d B=%0d P=%0d",
                             i, j, P);
                end

            end
        end

        $display("========================================");

        if (error_count == 0)
            $display("ALL 256 TEST CASES PASSED!");
        else
            $display("TOTAL FAILURES = %0d", error_count);

        $display("========================================");

        $finish;

    end

endmodule