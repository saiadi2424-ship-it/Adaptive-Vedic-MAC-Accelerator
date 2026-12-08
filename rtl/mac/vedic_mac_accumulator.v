module vedic_mac_accumulator (
    input  wire        clk,
    input  wire        reset,
    input  wire        enable,

    input  wire [7:0]  A,
    input  wire [7:0]  B,

    output wire [15:0] Product,
    output reg  [15:0] ACC,
    output wire [15:0] MAC_Result
);

    wire [15:0] add_result;

    vedic_8x8 multiplier (
        .A(A),
        .B(B),
        .P(Product)
    );

    hybrid_rca_cla_16bit adder (
        .A(Product),
        .B(ACC),
        .Cin(1'b0),
        .Sum(add_result),
        .Cout()
    );

    assign MAC_Result = add_result;

    always @(posedge clk) begin
        if (reset)
            ACC <= 16'b0;
        else if (enable)
            ACC <= add_result;
    end

endmodule