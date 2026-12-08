`timescale 1ns / 1ps

module tb_vedic_mac_accelerator;

    reg clk;
    reg reset;
    reg start;

    reg [7:0] A;
    reg [7:0] B;
    reg [15:0] ACC_in;

    wire [15:0] Product;
    wire [15:0] MAC_Result;

    wire busy;
    wire done;

    wire multiplier_enable;
    wire accumulator_enable;
    wire bypass_multiplier;
    wire [1:0] operation_mode;

    integer error_count;


    // ============================================================
    // DUT
    // ============================================================

    vedic_mac_accelerator uut (

        .clk(clk),
        .reset(reset),
        .start(start),

        .A(A),
        .B(B),
        .ACC_in(ACC_in),

        .Product(Product),
        .MAC_Result(MAC_Result),

        .busy(busy),
        .done(done),

        .multiplier_enable(multiplier_enable),
        .accumulator_enable(accumulator_enable),
        .bypass_multiplier(bypass_multiplier),
        .operation_mode(operation_mode)

    );


    // ============================================================
    // Clock
    // ============================================================

    always #5 clk = ~clk;


    // ============================================================
    // Test task
    // ============================================================

    task run_test;

        input [7:0]  test_A;
        input [7:0]  test_B;
        input [15:0] test_ACC;

        input [15:0] expected_product;
        input [15:0] expected_mac;

        begin

            // Wait until accelerator is idle
            @(negedge clk);

            while (busy)
                @(negedge clk);


            // Apply inputs
            A      = test_A;
            B      = test_B;
            ACC_in = test_ACC;

            // Start pulse
            start = 1'b1;

            @(negedge clk);

            start = 1'b0;


            // Wait for completion
            wait(done == 1'b1);

            #1;


            // Product check
            if (Product !== expected_product) begin

                $display("");
                $display("PRODUCT ERROR");
                $display("A              = %h", test_A);
                $display("B              = %h", test_B);
                $display("Expected Product = %h", expected_product);
                $display("Actual Product   = %h", Product);

                error_count = error_count + 1;

            end


            // MAC check
            if (MAC_Result !== expected_mac) begin

                $display("");
                $display("MAC ERROR");
                $display("A              = %h", test_A);
                $display("B              = %h", test_B);
                $display("ACC_in         = %h", test_ACC);
                $display("Expected MAC   = %h", expected_mac);
                $display("Actual MAC     = %h", MAC_Result);

                error_count = error_count + 1;

            end


            // Test result
            $display(
                "A=%02h B=%02h ACC=%04h | Product=%04h MAC=%04h | Mode=%02b Bypass=%b",
                test_A,
                test_B,
                test_ACC,
                Product,
                MAC_Result,
                operation_mode,
                bypass_multiplier
            );


            // Move away from DONE state
            @(negedge clk);

        end

    endtask


    // ============================================================
    // Main test sequence
    // ============================================================

    initial begin

        clk         = 1'b0;
        reset       = 1'b1;
        start       = 1'b0;

        A           = 8'd0;
        B           = 8'd0;
        ACC_in      = 16'd0;

        error_count = 0;


        // Reset
        #20;

        reset = 1'b0;


        // ========================================================
        // SPECIAL CASE TESTS
        // ========================================================

        // 1. Zero
        run_test(
            8'd0,
            8'd25,
            16'd10,
            16'd0,
            16'd10
        );


        // 2. A = 1
        run_test(
            8'd1,
            8'd25,
            16'd10,
            16'd25,
            16'd35
        );


        // 3. B = 1
        run_test(
            8'd15,
            8'd1,
            16'd20,
            16'd15,
            16'd35
        );


        // ========================================================
        // NORMAL VEDIC MULTIPLICATION
        // ========================================================

        // 4. 12 × 13 = 156
        run_test(
            8'd12,
            8'd13,
            16'd5,
            16'd156,
            16'd161
        );


        // 5. 19 × 7 = 133
        run_test(
            8'd19,
            8'd7,
            16'd100,
            16'd133,
            16'd233
        );


        // 6. 20 × 10 = 200
        run_test(
            8'd20,
            8'd10,
            16'd0,
            16'd200,
            16'd200
        );


        // 7. 255 × 255 = 65025
        run_test(
            8'd255,
            8'd255,
            16'd0,
            16'd65025,
            16'd65025
        );


        // 8. 100 × 10 = 1000
        run_test(
            8'd100,
            8'd10,
            16'd50,
            16'd1000,
            16'd1050
        );


        // 9. 64 × 1 bypass
        run_test(
            8'd64,
            8'd1,
            16'd50,
            16'd64,
            16'd114
        );


        // 10. Zero with accumulator
        run_test(
            8'd0,
            8'd50,
            16'd200,
            16'd0,
            16'd200
        );


        // ========================================================
        // FINAL RESULT
        // ========================================================

        #20;

        $display("");
        $display("==============================================");

        if (error_count == 0) begin

            $display("ALL TESTS PASSED");
            $display("ERROR COUNT = 0");

        end

        else begin

            $display("TEST FAILED");
            $display("ERROR COUNT = %0d", error_count);

        end

        $display("==============================================");

        $finish;

    end

endmodule