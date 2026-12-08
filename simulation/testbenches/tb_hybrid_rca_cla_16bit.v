`timescale 1ns / 1ps

module tb_hybrid_rca_cla_16bit;

    reg  [15:0] A;
    reg  [15:0] B;
    reg         Cin;

    wire [15:0] Sum;
    wire        Cout;

    reg  [16:0] expected;

    integer i;
    integer error_count;

    hybrid_rca_cla_16bit dut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin

        error_count = 0;

        $display("==========================================");
        $display("16-BIT HYBRID RCA-CLA ADDER TEST");
        $display("==========================================");

        // Test 1
        A = 16'd0;
        B = 16'd0;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected) begin
            $display("FAIL: A=%d B=%d Result=%d Expected=%d",
                     A, B, {Cout,Sum}, expected);
            error_count = error_count + 1;
        end
        else
            $display("PASS: 0 + 0 = 0");

        // Test 2
        A = 16'd10;
        B = 16'd20;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Test 3
        A = 16'd255;
        B = 16'd1;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Test 4
        A = 16'd1000;
        B = 16'd2000;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Test 5 - carry
        A = 16'hFFFF;
        B = 16'h0001;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Test 6 - maximum + maximum
        A = 16'hFFFF;
        B = 16'hFFFF;
        Cin = 1'b0;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Test 7 - carry input
        A = 16'd100;
        B = 16'd200;
        Cin = 1'b1;
        #10;

        expected = A + B + Cin;

        if ({Cout,Sum} !== expected)
            error_count = error_count + 1;

        // Random tests
        for (i = 0; i < 1000; i = i + 1) begin

            A = $random;
            B = $random;
            Cin = $random;
            #1;

            expected = A + B + Cin;

            if ({Cout,Sum} !== expected) begin
                error_count = error_count + 1;

                $display("FAIL: A=%h B=%h Cin=%b",
                         A, B, Cin);
            end

        end

        $display("==========================================");

        if (error_count == 0)
            $display("ALL HYBRID RCA-CLA TESTS PASSED!");
        else
            $display("TOTAL ERRORS = %0d", error_count);

        $display("==========================================");

        $finish;

    end

endmodule