module vedic_2x2 (
    input  [1:0] A,
    input  [1:0] B,
    output [3:0] P
);

    wire p0;
    wire x1, x2;
    wire sum1, carry1;
    wire p2, carry2;

    // Step 1: Vertical multiplication
    assign p0 = A[0] & B[0];

    // Step 2: Crosswise multiplication
    assign x1 = A[1] & B[0];
    assign x2 = A[0] & B[1];

    // Add crosswise products
    assign sum1   = x1 ^ x2;
    assign carry1 = x1 & x2;

    // Step 3: Most significant vertical multiplication
    assign p2 = (A[1] & B[1]) ^ carry1;
    assign carry2 = (A[1] & B[1]) & carry1;

    // Final product
    assign P[0] = p0;
    assign P[1] = sum1;
    assign P[2] = p2;
    assign P[3] = carry2;

endmodule