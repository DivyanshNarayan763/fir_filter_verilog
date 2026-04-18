module booth_mul_csa (
    input  signed [15:0] A,
    input  signed [15:0] B,
    output signed [39:0] P
);
    // Booth extension
    wire signed [17:0] B_ext = {B[15], B, 1'b0};
    // 40-bit partial products
    reg signed [39:0] pp [0:7];

    integer i;
    always @(*) begin
        for (i = 0; i < 8; i = i + 1) begin
            case (B_ext[2*i +: 3])

                3'b000, 3'b111: pp[i] = 40'd0;

                3'b001, 3'b010:
                    pp[i] = $signed(A) <<< (2*i);

                3'b011:
                    pp[i] = $signed(A) <<< (2*i + 1);

                3'b100:
                    pp[i] = -($signed(A) <<< (2*i + 1));

                3'b101, 3'b110:
                    pp[i] = -($signed(A) <<< (2*i));

                default:
                    pp[i] = 40'd0;

            endcase
        end
    end

    wire [39:0] s1, c1, s2, c2;
    wire [39:0] s3, c3, s4, c4;
    wire [39:0] s5, c5;
    wire [39:0] s6, c6;

    // Stage 1: 8 → 6
    csa csa1(pp[0], pp[1], pp[2], s1, c1);
    csa csa2(pp[3], pp[4], pp[5], s2, c2);

    // Stage 2: 6 → 4
    csa csa3(s1, c1, s2, s3, c3);
    csa csa4(c2, pp[6], pp[7], s4, c4);

    // Stage 3: 4 → 3
    csa csa5(s3, c3, s4, s5, c5);

    // Stage 4: 3 → 2
    csa csa6(s5, c5, c4, s6, c6);
    
    //Final HC addition
    wire [39:0] sum_out;
    wire cout_unused;

    han_carlson_40 hc (
        .A   (s6),
        .B   (c6),
        .Cin (1'b0),
        .Sum (sum_out),
        .Cout(cout_unused)
    );
    assign P = sum_out;

endmodule

