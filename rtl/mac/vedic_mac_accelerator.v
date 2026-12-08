`timescale 1ns / 1ps

module vedic_mac_accelerator (

    input  wire        clk,
    input  wire        reset,
    input  wire        start,

    input  wire [7:0]  A,
    input  wire [7:0]  B,
    input  wire [15:0] ACC_in,

    output wire [15:0] Product,
    output wire [15:0] MAC_Result,

    output wire        busy,
    output wire        done,

    output wire        multiplier_enable,
    output wire        accumulator_enable,
    output wire        bypass_multiplier,
    output wire [1:0]  operation_mode
);

    // ============================================================
    // Input registers
    // ============================================================

    reg [7:0] A_reg;
    reg [7:0] B_reg;

    reg [15:0] acc_reg;


    // ============================================================
    // Product paths
    // ============================================================

    wire [15:0] vedic_product;

    reg [15:0] selected_product;


    // ============================================================
    // MAC adder
    // ============================================================

    wire [15:0] mac_sum;


    // ============================================================
    // Adaptive FSM
    // ============================================================

    adaptive_control_fsm u_fsm (

        .clk(clk),
        .reset(reset),
        .start(start),

        .A_latched(A_reg),
        .B_latched(B_reg),

        .busy(busy),
        .done(done),

        .multiplier_enable(multiplier_enable),
        .accumulator_enable(accumulator_enable),
        .bypass_multiplier(bypass_multiplier),

        .operation_mode(operation_mode)

    );


    // ============================================================
    // Vedic 8x8 multiplier
    // ============================================================

    vedic_8x8 u_vedic (

        .A(A_reg),
        .B(B_reg),
        .P(vedic_product)

    );


    // ============================================================
    // Adaptive product selection
    // ============================================================

    always @(*) begin

        if (bypass_multiplier) begin

            if ((A_reg == 8'd0) || (B_reg == 8'd0))
                selected_product = 16'd0;

            else if (A_reg == 8'd1)
                selected_product = {8'd0, B_reg};

            else if (B_reg == 8'd1)
                selected_product = {8'd0, A_reg};

            else
                selected_product = 16'd0;

        end

        else begin

            selected_product = vedic_product;

        end

    end


    assign Product = selected_product;


    // ============================================================
    // Hybrid RCA-CLA MAC adder
    // ============================================================

    hybrid_rca_cla_16bit u_mac_adder (

        .A(selected_product),
        .B(acc_reg),
        .Cin(1'b0),
        .Sum(mac_sum),
        .Cout()

    );


    // ============================================================
    // Input + accumulator registers
    // ============================================================

    always @(posedge clk) begin

        if (reset) begin

            A_reg   <= 8'd0;
            B_reg   <= 8'd0;
            acc_reg <= 16'd0;

        end

        else begin

            // Capture a new transaction
            if (start && !busy) begin

                A_reg   <= A;
                B_reg   <= B;
                acc_reg <= ACC_in;

            end

            // Perform exactly one MAC accumulation
            else if (accumulator_enable) begin

                acc_reg <= mac_sum;

            end

        end

    end


    assign MAC_Result = acc_reg;

endmodule