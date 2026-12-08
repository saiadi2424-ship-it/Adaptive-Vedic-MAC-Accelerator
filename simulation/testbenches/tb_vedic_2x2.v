// Test All Combinations
`timescale 1ns / 1ps

module tb_vedic_2x2;

    reg [1:0] A;
    reg [1:0] B;
    wire [3:0] P;

    integer i, j;
    integer expected;

    vedic_2x2 dut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin

        $display("========================================");
        $display("2x2 VEDIC MULTIPLIER EXHAUSTIVE TEST");
        $display("========================================");

        for (i = 0; i < 4; i = i + 1) begin
            for (j = 0; j < 4; j = j + 1) begin

                A = i;
                B = j;

                #10;

                expected = i * j;

                if (P !== expected)
                    $display("FAIL: A=%0d B=%0d P=%0d Expected=%0d",
                             i, j, P, expected);
                else
                    $display("PASS: A=%0d B=%0d P=%0d",
                             i, j, P);

            end
        end

        $display("========================================");
        $display("SIMULATION COMPLETED");
        $display("========================================");

        $finish;

    end

endmodule