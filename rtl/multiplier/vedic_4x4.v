module vedic_4x4(
    input  [3:0] A,
    input  [3:0] B,
    output [7:0] P
);

    wire [3:0] p0, p1, p2, p3;

    vedic_2x2 u0 (
        .A(A[1:0]),
        .B(B[1:0]),
        .P(p0)
    );

    vedic_2x2 u1 (
        .A(A[3:2]),
        .B(B[1:0]),
        .P(p1)
    );

    vedic_2x2 u2 (
        .A(A[1:0]),
        .B(B[3:2]),
        .P(p2)
    );

    vedic_2x2 u3 (
        .A(A[3:2]),
        .B(B[3:2]),
        .P(p3)
    );

    assign P = p0 + ((p1 + p2) << 2) + (p3 << 4);

endmodule