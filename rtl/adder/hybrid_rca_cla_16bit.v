module hybrid_rca_cla_16bit (
    input  [15:0] A,
    input  [15:0] B,
    input         Cin,
    output [15:0] Sum,
    output        Cout
);

    wire carry_lower;

    // Lower 8 bits: Ripple Carry Adder
    rca_8bit rca_lower (
        .A(A[7:0]),
        .B(B[7:0]),
        .Cin(Cin),
        .Sum(Sum[7:0]),
        .Cout(carry_lower)
    );

    // Upper 8 bits: Carry Look-Ahead Adder
    // Two 4-bit CLA blocks
    wire carry_upper;

    cla_4bit cla_upper_low (
        .A(A[11:8]),
        .B(B[11:8]),
        .Cin(carry_lower),
        .Sum(Sum[11:8]),
        .Cout(carry_upper)
    );

    cla_4bit cla_upper_high (
        .A(A[15:12]),
        .B(B[15:12]),
        .Cin(carry_upper),
        .Sum(Sum[15:12]),
        .Cout(Cout)
    );

endmodule