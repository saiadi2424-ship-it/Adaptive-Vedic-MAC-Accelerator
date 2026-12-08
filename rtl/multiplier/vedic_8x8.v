module vedic_8x8 (
    input  [7:0] A,
    input  [7:0] B,
    output [15:0] P
);

    // Partial products from four 4x4 Vedic multipliers
    wire [7:0] p0, p1, p2, p3;

    // Lower 4 bits × Lower 4 bits
    vedic_4x4 u0 (
        .A(A[3:0]),
        .B(B[3:0]),
        .P(p0)
    );

    // Upper 4 bits × Lower 4 bits
    vedic_4x4 u1 (
        .A(A[7:4]),
        .B(B[3:0]),
        .P(p1)
    );

    // Lower 4 bits × Upper 4 bits
    vedic_4x4 u2 (
        .A(A[3:0]),
        .B(B[7:4]),
        .P(p2)
    );

    // Upper 4 bits × Upper 4 bits
    vedic_4x4 u3 (
        .A(A[7:4]),
        .B(B[7:4]),
        .P(p3)
    );

    // Combine partial products
    assign P = p0 + ((p1 + p2) << 4) + (p3 << 8);

endmodule