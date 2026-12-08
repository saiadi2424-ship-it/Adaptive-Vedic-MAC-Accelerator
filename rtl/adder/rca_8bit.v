module rca_8bit (
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    output [7:0] Sum,
    output       Cout
);

    wire [8:0] C;

    assign C[0] = Cin;

    genvar i;

    generate
        for (i = 0; i < 8; i = i + 1) begin : RCA_STAGE

            full_adder fa (
                .A(A[i]),
                .B(B[i]),
                .Cin(C[i]),
                .Sum(Sum[i]),
                .Cout(C[i+1])
            );

        end
    endgenerate

    assign Cout = C[8];

endmodule