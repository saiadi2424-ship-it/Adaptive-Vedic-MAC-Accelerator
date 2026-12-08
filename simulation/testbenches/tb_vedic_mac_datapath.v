
module tb_vedic_mac_datapath;

    reg  [7:0]  A;
    reg  [7:0]  B;
    reg  [15:0] ACC_in;

    wire [15:0] Product;
    wire [15:0] MAC_Result;

    reg  [15:0] expected;
    integer error_count;
    integer i;

    vedic_mac_datapath dut (
        .A(A),
        .B(B),
        .ACC_in(ACC_in),
        .Product(Product),
        .MAC_Result(MAC_Result)
    );

    task check_result;
        begin
            #2;

            expected = Product + ACC_in;

            if (MAC_Result !== expected) begin
                $display("FAIL: A=%h B=%h ACC=%h Product=%h Result=%h Expected=%h",
                         A, B, ACC_in, Product, MAC_Result, expected);
                error_count = error_count + 1;
            end
            else begin
                $display("PASS: A=%h B=%h ACC=%h Product=%h Result=%h",
                         A, B, ACC_in, Product, MAC_Result);
            end
        end
    endtask

    initial begin

        error_count = 0;

        $display("==============================================");
        $display("        8x8 VEDIC MAC DATAPATH TEST");
        $display("==============================================");

        // Test 1
        A = 8'd3;
        B = 8'd4;
        ACC_in = 16'd0;
        check_result;

        // Test 2
        A = 8'd5;
        B = 8'd6;
        ACC_in = 16'd10;
        check_result;

        // Test 3
        A = 8'd10;
        B = 8'd20;
        ACC_in = 16'd100;
        check_result;

        // Test 4
        A = 8'd255;
        B = 8'd255;
        ACC_in = 16'd0;
        check_result;

        // Test 5
        A = 8'd100;
        B = 8'd50;
        ACC_in = 16'd1000;
        check_result;

        // Test 6
        A = 8'd0;
        B = 8'd255;
        ACC_in = 16'd1234;
        check_result;

        // Test 7
        A = 8'd255;
        B = 8'd1;
        ACC_in = 16'd5000;
        check_result;

        // Random tests
        $display("----------------------------------------------");
        $display("             RANDOM TESTS");
        $display("----------------------------------------------");

        for (i = 0; i < 1000; i = i + 1) begin

            A = $random;
            B = $random;
            ACC_in = $random;

            check_result;

        end

        $display("==============================================");

        if (error_count == 0)
            $display("ALL MAC DATAPATH TESTS PASSED!");
        else
            $display("TOTAL ERRORS = %0d", error_count);

        $display("==============================================");

        $finish;

    end

endmodule