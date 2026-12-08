`timescale 1ns / 1ps

module tb_vedic_mac_accumulator;

    reg clk;
    reg reset;
    reg enable;

    reg [7:0] A;
    reg [7:0] B;

    wire [15:0] Product;
    wire [15:0] ACC;
    wire [15:0] MAC_Result;

    reg [15:0] expected_acc;

    integer error_count;
    integer i;

    vedic_mac_accumulator dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .A(A),
        .B(B),
        .Product(Product),
        .ACC(ACC),
        .MAC_Result(MAC_Result)
    );

    always #5 clk = ~clk;

    task check_acc;
        begin
            @(posedge clk);
            #1;

            expected_acc = expected_acc + Product;

            if (ACC !== expected_acc) begin
                $display("FAIL: A=%h B=%h Product=%h ACC=%h Expected=%h",
                         A, B, Product, ACC, expected_acc);
                error_count = error_count + 1;
            end
            else begin
                $display("PASS: A=%h B=%h Product=%h ACC=%h",
                         A, B, Product, ACC);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        enable = 0;

        A = 0;
        B = 0;

        expected_acc = 0;
        error_count = 0;

        $display("==============================================");
        $display("      VEDIC MAC ACCUMULATOR TEST");
        $display("==============================================");

        #12;

        reset = 0;
        enable = 1;

        // Test 1: 3*4 = 12
        A = 8'd3;
        B = 8'd4;
        check_acc;

        // Test 2: 5*6 = 30, ACC = 42
        A = 8'd5;
        B = 8'd6;
        check_acc;

        // Test 3: 2*10 = 20, ACC = 62
        A = 8'd2;
        B = 8'd10;
        check_acc;

        // Test 4: 10*20 = 200, ACC = 262
        A = 8'd10;
        B = 8'd20;
        check_acc;

        // Test 5
        A = 8'd100;
        B = 8'd5;
        check_acc;

        // Reset accumulator
        @(posedge clk);
        #1;

        reset = 1;
        enable = 0;

        @(posedge clk);
        #1;

        expected_acc = 0;

        if (ACC !== 16'd0) begin
            $display("FAIL: Reset ACC=%h Expected=0000", ACC);
            error_count = error_count + 1;
        end
        else begin
            $display("PASS: Accumulator Reset");
        end

        reset = 0;
        enable = 1;

        $display("----------------------------------------------");
        $display("             RANDOM MAC TESTS");
        $display("----------------------------------------------");

        for (i = 0; i < 1000; i = i + 1) begin

            A = $random;
            B = $random;

            @(posedge clk);
            #1;

            expected_acc = expected_acc + Product;

            if (ACC !== expected_acc) begin
                $display("FAIL: A=%h B=%h Product=%h ACC=%h Expected=%h",
                         A, B, Product, ACC, expected_acc);
                error_count = error_count + 1;
            end

        end

        $display("==============================================");

        if (error_count == 0)
            $display("ALL MAC ACCUMULATOR TESTS PASSED!");
        else
            $display("TOTAL ERRORS = %0d", error_count);

        $display("==============================================");

        $finish;

    end

endmodule