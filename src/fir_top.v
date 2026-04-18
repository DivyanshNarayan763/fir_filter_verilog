module fir_filter_31tap_sym (
    input  wire                     clk,
    input  wire                     rst,
    input  wire [1:0]               mode,
    input  wire signed [15:0]       x_in,
    output reg  signed [15:0]       y_out
);
    reg signed [15:0] x_reg [0:30];
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 31; i = i + 1)
                x_reg[i] <= 0;
        end else begin
            x_reg[0] <= x_in;
            for (i = 1; i < 31; i = i + 1)
                x_reg[i] <= x_reg[i-1];
        end
    end
    reg signed [15:0] coeffs [0:15];

    ​
always @(*) begin
    case (mode)
        2'b00: begin	//LPF 5KHz
            coeffs[0]  = 16'sd148;
            coeffs[1]  = 16'sd265;
            coeffs[2]  = 16'sd498;
            coeffs[3]  = 16'sd892;
            coeffs[4]  = 16'sd1467;
            coeffs[5]  = 16'sd2214;
            coeffs[6]  = 16'sd3076;
            coeffs[7]  = 16'sd3964;
            coeffs[8]  = 16'sd4765;
            coeffs[9]  = 16'sd5350;
            coeffs[10] = 16'sd5607;
            coeffs[11] = 16'sd5450;
            coeffs[12] = 16'sd4835;
            coeffs[13] = 16'sd3765;
            coeffs[14] = 16'sd2296;
            coeffs[15] = 16'sd552;
        end
        2'b01: begin	//HPF 5KHz
            coeffs[0]  = -16'sd148;
            coeffs[1]  = -16'sd265;
            coeffs[2]  = -16'sd498;
            coeffs[3]  = -16'sd892;
            coeffs[4]  = -16'sd1467;
            coeffs[5]  = -16'sd2214;
            coeffs[6]  = -16'sd3076;
            coeffs[7]  = -16'sd3964;
            coeffs[8]  = -16'sd4765;
            coeffs[9]  = -16'sd5350;
            coeffs[10] = 16'sd27261;   // center tap
            coeffs[11] = -16'sd5450;
            coeffs[12] = -16'sd4835;
            coeffs[13] = -16'sd3765;
            coeffs[14] = -16'sd2296;
            coeffs[15] = -16'sd552;
        end
        2'b10: begin	//BPF 4-8KHz
            coeffs[0]  = -16'sd95;
            coeffs[1]  = -16'sd180;
            coeffs[2]  = -16'sd320;
            coeffs[3]  = -16'sd480;
            coeffs[4]  = -16'sd550;
            coeffs[5]  = -16'sd420;
            coeffs[6]  = 16'sd0;
            coeffs[7]  = 16'sd780;
            coeffs[8]  = 16'sd1850;
            coeffs[9]  = 16'sd3050;
            coeffs[10] = 16'sd4150;
            coeffs[11] = 16'sd4800;
            coeffs[12] = 16'sd4700;
            coeffs[13] = 16'sd3650;
            coeffs[14] = 16'sd1700;
            coeffs[15] = 16'sd200;
        end
        default: begin
            coeffs[0]  = 16'sd148;
            coeffs[1]  = 16'sd265;
            coeffs[2]  = 16'sd498;
            coeffs[3]  = 16'sd892;
            coeffs[4]  = 16'sd1467;
            coeffs[5]  = 16'sd2214;
            coeffs[6]  = 16'sd3076;
            coeffs[7]  = 16'sd3964;
            coeffs[8]  = 16'sd4765;
            coeffs[9]  = 16'sd5350;
            coeffs[10] = 16'sd5607;
            coeffs[11] = 16'sd5450;
            coeffs[12] = 16'sd4835;
            coeffs[13] = 16'sd3765;
            coeffs[14] = 16'sd2296;
            coeffs[15] = 16'sd552;
        end
    endcase
end
    wire signed [16:0] pair_sum [0:14];

    genvar j;
    generate
        for (j = 0; j < 15; j = j + 1) begin : PAIRS
            assign pair_sum[j] = x_reg[j] + x_reg[30-j];
        end
    endgenerate
    wire signed [39:0] mult_out [0:15];

    generate
        for (j = 0; j < 15; j = j + 1) begin : MULTS
            booth_mul_csa mul_inst (
                .A(pair_sum[j]),
                .B(coeffs[j]),
                .P(mult_out[j])
            );
        end
    endgenerate

    booth_mul_csa center_mul (
        .A(x_reg[15]),
        .B(coeffs[15]),
        .P(mult_out[15])
    );
	
    wire [39:0] s1, c1, s2, c2, s3, c3, s4, c4, s5, c5;

    // Stage 1: 16 → 11
    csa csa1(mult_out[0], mult_out[1], mult_out[2], s1, c1);
    csa csa2(mult_out[3], mult_out[4], mult_out[5], s2, c2);
    csa csa3(mult_out[6], mult_out[7], mult_out[8], s3, c3);
    csa csa4(mult_out[9], mult_out[10], mult_out[11], s4, c4);
    csa csa5(mult_out[12], mult_out[13], mult_out[14], s5, c5);

    wire [39:0] s6, c6, s7, c7;

    // Stage 2
    csa csa6(s1, c1, s2, s6, c6);
    csa csa7(s3, c3, s4, s7, c7);

    // Stage 3
    wire [39:0] s8, c8;
    csa csa8(s6, c6, s7, s8, c8);

    // Stage 4
    wire [39:0] s9, c9;
    csa csa9(s8, c8, c7, s9, c9);

    // Final stage with leftover signals
    wire [39:0] s_final, c_final;
    csa csa10(s9, c9, mult_out[15], s_final, c_final);

    wire [39:0] y_internal;
    wire cout_unused;

    han_carlson_40 hc (
        .A   (s_final),
        .B   (c_final),
        .Cin (1'b0),
        .Sum (y_internal),
        .Cout(cout_unused)
    );

    wire signed [39:0] y_round;
    assign y_round = y_internal + (1 << 15);

    always @(posedge clk or posedge rst) begin
        if (rst)
            y_out <= 0;
        else
            y_out <= y_round[31:16];
    end

endmodule

