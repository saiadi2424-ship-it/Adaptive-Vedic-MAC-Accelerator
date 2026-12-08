`timescale 1ns / 1ps

module vedic_mac_axi #(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 6
)(
    input wire S_AXI_ACLK,
    input wire S_AXI_ARESETN,

    input wire [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
    input wire [2:0] S_AXI_AWPROT,
    input wire S_AXI_AWVALID,
    output wire S_AXI_AWREADY,

    input wire [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
    input wire [(C_S_AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB,
    input wire S_AXI_WVALID,
    output wire S_AXI_WREADY,

    output wire [1:0] S_AXI_BRESP,
    output wire S_AXI_BVALID,
    input wire S_AXI_BREADY,

    input wire [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
    input wire [2:0] S_AXI_ARPROT,
    input wire S_AXI_ARVALID,
    output wire S_AXI_ARREADY,

    output wire [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
    output wire [1:0] S_AXI_RRESP,
    output wire S_AXI_RVALID,
    input wire S_AXI_RREADY
);

    // ============================================================
    // AXI register interface
    // ============================================================

    reg aw_pending;
    reg w_pending;

    reg [C_S_AXI_ADDR_WIDTH-1:0] awaddr_reg;
    reg [C_S_AXI_DATA_WIDTH-1:0] wdata_reg;
    reg [(C_S_AXI_DATA_WIDTH/8)-1:0] wstrb_reg;

    reg bvalid_reg;
    reg rvalid_reg;

    reg [C_S_AXI_DATA_WIDTH-1:0] rdata_reg;


    assign S_AXI_AWREADY =
        !aw_pending && !bvalid_reg;

    assign S_AXI_WREADY =
        !w_pending && !bvalid_reg;

    assign S_AXI_BVALID = bvalid_reg;
    assign S_AXI_BRESP  = 2'b00;

    assign S_AXI_ARREADY =
        !rvalid_reg;

    assign S_AXI_RVALID = rvalid_reg;
    assign S_AXI_RRESP  = 2'b00;
    assign S_AXI_RDATA  = rdata_reg;


    // ============================================================
    // Accelerator registers
    // ============================================================

    reg [7:0]  A_reg;
    reg [7:0]  B_reg;
    reg [15:0] ACC_in_reg;

    reg start_reg;

    reg done_latched;


    // ============================================================
    // Accelerator outputs
    // ============================================================

    wire [15:0] Product;
    wire [15:0] MAC_Result;

    wire busy;
    wire done;

    wire multiplier_enable;
    wire accumulator_enable;
    wire bypass_multiplier;

    wire [1:0] operation_mode;


    // ============================================================
    // Vedic MAC Accelerator
    // ============================================================

    vedic_mac_accelerator u_accelerator (

        .clk                (S_AXI_ACLK),
        .reset              (~S_AXI_ARESETN),
        .start              (start_reg),

        .A                  (A_reg),
        .B                  (B_reg),
        .ACC_in             (ACC_in_reg),

        .Product            (Product),
        .MAC_Result         (MAC_Result),

        .busy               (busy),
        .done               (done),

        .multiplier_enable  (multiplier_enable),
        .accumulator_enable (accumulator_enable),
        .bypass_multiplier  (bypass_multiplier),
        .operation_mode     (operation_mode)
    );


    // ============================================================
    // AXI + accelerator control
    // ============================================================

    always @(posedge S_AXI_ACLK) begin

        if (!S_AXI_ARESETN) begin

            aw_pending  <= 1'b0;
            w_pending   <= 1'b0;

            awaddr_reg  <= 6'd0;
            wdata_reg   <= 32'd0;
            wstrb_reg   <= 4'd0;

            bvalid_reg  <= 1'b0;

            rvalid_reg  <= 1'b0;
            rdata_reg   <= 32'd0;

            A_reg       <= 8'd0;
            B_reg       <= 8'd0;
            ACC_in_reg  <= 16'd0;

            start_reg   <= 1'b0;
            done_latched <= 1'b0;

        end
        else begin

            // ----------------------------------------------------
            // Start is a one-cycle pulse
            // ----------------------------------------------------

            start_reg <= 1'b0;


            // ----------------------------------------------------
            // Capture AXI write address
            // ----------------------------------------------------

            if (S_AXI_AWVALID && S_AXI_AWREADY) begin

                awaddr_reg <= S_AXI_AWADDR;
                aw_pending <= 1'b1;

            end


            // ----------------------------------------------------
            // Capture AXI write data
            // ----------------------------------------------------

            if (S_AXI_WVALID && S_AXI_WREADY) begin

                wdata_reg <= S_AXI_WDATA;
                wstrb_reg <= S_AXI_WSTRB;
                w_pending <= 1'b1;

            end


            // ----------------------------------------------------
            // Execute completed AXI write transaction
            // ----------------------------------------------------

            if (aw_pending && w_pending && !bvalid_reg) begin

                case (awaddr_reg[5:2])

                    // CONTROL - 0x00
                    4'h0: begin

                        if (wstrb_reg[0] && wdata_reg[0]) begin

                            if (!busy) begin
                                start_reg    <= 1'b1;
                                done_latched <= 1'b0;
                            end

                        end

                    end


                    // A_INPUT - 0x08
                    4'h2: begin

                        if (wstrb_reg[0])
                            A_reg <= wdata_reg[7:0];

                    end


                    // B_INPUT - 0x0C
                    4'h3: begin

                        if (wstrb_reg[0])
                            B_reg <= wdata_reg[7:0];

                    end


                    // ACC_INPUT - 0x10
                    4'h4: begin

                        if (wstrb_reg[0])
                            ACC_in_reg <= wdata_reg[15:0];

                    end


                    default: begin
                    end

                endcase

                aw_pending <= 1'b0;
                w_pending  <= 1'b0;

                bvalid_reg <= 1'b1;

            end


            // ----------------------------------------------------
            // AXI write response
            // ----------------------------------------------------

            if (bvalid_reg && S_AXI_BREADY)
                bvalid_reg <= 1'b0;


            // ----------------------------------------------------
            // Latch accelerator DONE
            // ----------------------------------------------------

            if (done)
                done_latched <= 1'b1;


            // ----------------------------------------------------
            // AXI read transaction
            // ----------------------------------------------------

            if (S_AXI_ARVALID && S_AXI_ARREADY) begin

                case (S_AXI_ARADDR[5:2])

                    // CONTROL
                    4'h0:
                        rdata_reg <= 32'd0;


                    // STATUS - 0x04
                    // bit 0 = busy
                    // bit 1 = done
                    4'h1:
                        rdata_reg <= {
                            30'd0,
                            done_latched,
                            busy
                        };


                    // A_INPUT - 0x08
                    4'h2:
                        rdata_reg <= {24'd0, A_reg};


                    // B_INPUT - 0x0C
                    4'h3:
                        rdata_reg <= {24'd0, B_reg};


                    // ACC_INPUT - 0x10
                    4'h4:
                        rdata_reg <= {16'd0, ACC_in_reg};


                    // PRODUCT - 0x14
                    4'h5:
                        rdata_reg <= {16'd0, Product};


                    // MAC_RESULT - 0x18
                    4'h6:
                        rdata_reg <= {16'd0, MAC_Result};


                    // OPERATION - 0x1C
                    4'h7:
                        rdata_reg <= {
                            30'd0,
                            operation_mode
                        };


                    default:
                        rdata_reg <= 32'd0;

                endcase

                rvalid_reg <= 1'b1;

            end


            // ----------------------------------------------------
            // AXI read response
            // ----------------------------------------------------

            if (rvalid_reg && S_AXI_RREADY)
                rvalid_reg <= 1'b0;

        end

    end

endmodule