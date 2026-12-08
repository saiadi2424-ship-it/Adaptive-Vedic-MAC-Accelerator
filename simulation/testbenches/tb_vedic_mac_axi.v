`timescale 1ns / 1ps

module tb_vedic_mac_axi;

    reg clk;
    reg resetn;

    reg [5:0]  awaddr;
    reg        awvalid;
    wire       awready;

    reg [31:0] wdata;
    reg [3:0]  wstrb;
    reg        wvalid;
    wire       wready;

    wire [1:0] bresp;
    wire       bvalid;
    reg        bready;

    reg [5:0] araddr;
    reg       arvalid;
    wire      arready;

    wire [31:0] rdata;
    wire [1:0]  rresp;
    wire        rvalid;
    reg         rready;

    integer error_count;

    //============================================================
    // DUT
    //============================================================

    vedic_mac_axi dut (
        .S_AXI_ACLK    (clk),
        .S_AXI_ARESETN (resetn),

        .S_AXI_AWADDR  (awaddr),
        .S_AXI_AWPROT  (3'b000),
        .S_AXI_AWVALID (awvalid),
        .S_AXI_AWREADY (awready),

        .S_AXI_WDATA   (wdata),
        .S_AXI_WSTRB   (wstrb),
        .S_AXI_WVALID  (wvalid),
        .S_AXI_WREADY  (wready),

        .S_AXI_BRESP   (bresp),
        .S_AXI_BVALID  (bvalid),
        .S_AXI_BREADY  (bready),

        .S_AXI_ARADDR  (araddr),
        .S_AXI_ARPROT  (3'b000),
        .S_AXI_ARVALID (arvalid),
        .S_AXI_ARREADY (arready),

        .S_AXI_RDATA   (rdata),
        .S_AXI_RRESP   (rresp),
        .S_AXI_RVALID  (rvalid),
        .S_AXI_RREADY  (rready)
    );

    //============================================================
    // Clock
    //============================================================

    always #5 clk = ~clk;

    //============================================================
    // AXI Write Task
    //============================================================

    task axi_write;
        input [5:0] addr;
        input [31:0] data;

        begin
            @(negedge clk);

            awaddr  = addr;
            awvalid = 1'b1;

            wdata   = data;
            wstrb   = 4'hF;
            wvalid  = 1'b1;

            wait(awready && wready);

            @(negedge clk);

            awvalid = 1'b0;
            wvalid  = 1'b0;

            wait(bvalid);

            @(negedge clk);
            bready = 1'b1;

            @(negedge clk);
            bready = 1'b0;
        end
    endtask

    //============================================================
    // AXI Read Task
    //============================================================

    task axi_read;
        input [5:0] addr;
        output [31:0] data;

        begin
            @(negedge clk);

            araddr  = addr;
            arvalid = 1'b1;

            wait(arready);

            @(negedge clk);
            arvalid = 1'b0;

            wait(rvalid);

            data = rdata;

            @(negedge clk);
            rready = 1'b1;

            @(negedge clk);
            rready = 1'b0;
        end
    endtask

    //============================================================
    // Main Test
    //============================================================

    reg [31:0] read_data;

    initial begin

        clk         = 1'b0;
        resetn      = 1'b0;

        awaddr      = 6'd0;
        awvalid     = 1'b0;

        wdata       = 32'd0;
        wstrb       = 4'd0;
        wvalid      = 1'b0;
        bready      = 1'b0;

        araddr      = 6'd0;
        arvalid     = 1'b0;
        rready      = 1'b0;

        error_count = 0;

        // Reset
        #20;
        resetn = 1'b1;

        //========================================================
        // Test 1: 12 × 13 + 5 = 161
        //========================================================

        axi_write(6'h08, 32'd12);
        axi_write(6'h0C, 32'd13);
        axi_write(6'h10, 32'd5);

        // START
        axi_write(6'h00, 32'h00000001);

        // Wait for DONE
        repeat(5)
            @(posedge clk);

        axi_read(6'h14, read_data);

        if (read_data[15:0] !== 16'd156) begin
            $display("FAIL: PRODUCT expected 156, got %d",
                     read_data[15:0]);
            error_count = error_count + 1;
        end
        else
            $display("PASS: PRODUCT = 156");

        axi_read(6'h18, read_data);

        if (read_data[15:0] !== 16'd161) begin
            $display("FAIL: MAC expected 161, got %d",
                     read_data[15:0]);
            error_count = error_count + 1;
        end
        else
            $display("PASS: MAC_RESULT = 161");


        //========================================================
        // Test 2: A = 1 bypass
        // 1 × 25 + 10 = 35
        //========================================================

        axi_write(6'h08, 32'd1);
        axi_write(6'h0C, 32'd25);
        axi_write(6'h10, 32'd10);

        axi_write(6'h00, 32'h00000001);

        repeat(5)
            @(posedge clk);

        axi_read(6'h14, read_data);

        if (read_data[15:0] !== 16'd25) begin
            $display("FAIL: A=1 Product");
            error_count = error_count + 1;
        end
        else
            $display("PASS: A=1 BYPASS PRODUCT = 25");

        axi_read(6'h18, read_data);

        if (read_data[15:0] !== 16'd35) begin
            $display("FAIL: A=1 MAC");
            error_count = error_count + 1;
        end
        else
            $display("PASS: A=1 BYPASS MAC = 35");


        //========================================================
        // Test 3: B = 0 bypass
        // 50 × 0 + 200 = 200
        //========================================================

        axi_write(6'h08, 32'd50);
        axi_write(6'h0C, 32'd0);
        axi_write(6'h10, 32'd200);

        axi_write(6'h00, 32'h00000001);

        repeat(5)
            @(posedge clk);

        axi_read(6'h18, read_data);

        if (read_data[15:0] !== 16'd200) begin
            $display("FAIL: B=0 MAC");
            error_count = error_count + 1;
        end
        else
            $display("PASS: B=0 BYPASS MAC = 200");


        //========================================================
        // Final
        //========================================================

        $display("----------------------------------------");

        if (error_count == 0)
            $display("ALL AXI TESTS PASSED - ERROR COUNT = 0");
        else
            $display("AXI TEST FAILED - ERROR COUNT = %0d",
                     error_count);

        $display("----------------------------------------");

        #20;
        $finish;

    end

endmodule