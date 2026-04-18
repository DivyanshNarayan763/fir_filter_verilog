module fir_tb;

    reg clk = 0;
    reg rst;
    reg [1:0] mode;
    reg signed [15:0] x_in;
    wire signed [15:0] y_out;

    // DUT
    fir_filter_31tap_sym dut (
        .clk(clk),
        .rst(rst),
        .mode(mode),
        .x_in(x_in),
        .y_out(y_out)
    );

    // Clock
    always #10 clk = ~clk;
    reg signed [15:0] x_ref [0:30];
    reg signed [15:0] coeffs [0:30];

    integer i;

    // Shift register (reference)
    always @(posedge clk) begin
        x_ref[0] <= x_in;
        for (i = 1; i < 31; i = i + 1)
            x_ref[i] <= x_ref[i-1];
    end

    // Full 31-tap coefficients (expanded symmetry)
    
always @(*) begin
    case (mode)

        // =========================
        // LPF
        // =========================
        2'b00: begin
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

            // symmetric part
            coeffs[16] = coeffs[14];
            coeffs[17] = coeffs[13];
            coeffs[18] = coeffs[12];
            coeffs[19] = coeffs[11];
            coeffs[20] = coeffs[10];
            coeffs[21] = coeffs[9];
            coeffs[22] = coeffs[8];
            coeffs[23] = coeffs[7];
            coeffs[24] = coeffs[6];
            coeffs[25] = coeffs[5];
            coeffs[26] = coeffs[4];
            coeffs[27] = coeffs[3];
            coeffs[28] = coeffs[2];
            coeffs[29] = coeffs[1];
            coeffs[30] = coeffs[0];
        end

        // =========================
        // HPF
        // =========================
        2'b01: begin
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
            coeffs[10] = 16'sd27261;
            coeffs[11] = -16'sd5450;
            coeffs[12] = -16'sd4835;
            coeffs[13] = -16'sd3765;
            coeffs[14] = -16'sd2296;
            coeffs[15] = -16'sd552;

            // symmetric
            coeffs[16] = coeffs[14];
            coeffs[17] = coeffs[13];
            coeffs[18] = coeffs[12];
            coeffs[19] = coeffs[11];
            coeffs[20] = coeffs[10];
            coeffs[21] = coeffs[9];
            coeffs[22] = coeffs[8];
            coeffs[23] = coeffs[7];
            coeffs[24] = coeffs[6];
            coeffs[25] = coeffs[5];
            coeffs[26] = coeffs[4];
            coeffs[27] = coeffs[3];
            coeffs[28] = coeffs[2];
            coeffs[29] = coeffs[1];
            coeffs[30] = coeffs[0];
        end

        // =========================
        // BPF
        // =========================
        2'b10: begin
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

            // symmetric
            coeffs[16] = coeffs[14];
            coeffs[17] = coeffs[13];
            coeffs[18] = coeffs[12];
            coeffs[19] = coeffs[11];
            coeffs[20] = coeffs[10];
            coeffs[21] = coeffs[9];
            coeffs[22] = coeffs[8];
            coeffs[23] = coeffs[7];
            coeffs[24] = coeffs[6];
            coeffs[25] = coeffs[5];
            coeffs[26] = coeffs[4];
            coeffs[27] = coeffs[3];
            coeffs[28] = coeffs[2];
            coeffs[29] = coeffs[1];
            coeffs[30] = coeffs[0];
        end

    endcase
end


    // Reference FIR computation
    reg signed [63:0] ref_acc;
    reg signed [15:0] ref_out;

    always @(*) begin
        ref_acc = 0;
        for (i = 0; i < 31; i = i + 1)
            ref_acc = ref_acc + x_ref[i] * coeffs[i];

        // Match DUT scaling
        ref_acc = ref_acc + (1 << 15);
        ref_out = ref_acc[31:16];
    end

    // =========================
    // CHECKER
    // =========================
    integer errors = 0;

    always @(posedge clk) begin
        if (!rst) begin
            if (y_out !== ref_out) begin
                $display("ERROR at time %0t: DUT=%d REF=%d",
                         $time, y_out, ref_out);
                errors = errors + 1;
            end
        end
    end

    // =========================
    // TEST SEQUENCE
    // =========================
    integer k;

    initial begin
        rst = 1;
        x_in = 0;
        mode = 2'b00;

        #50 rst = 0;

        // -------------------------
        // TEST 1: Impulse
        // -------------------------
        $display("Testing IMPULSE...");
        x_in = 16'sd1; #20;
        x_in = 0;
        repeat(40) #20;

        // -------------------------
        // TEST 2: DC input
        // -------------------------
        $display("Testing DC...");
        for (k = 0; k < 50; k = k + 1) begin
            x_in = 16'sd1000;
            #20;
        end

        // -------------------------
        // TEST 3: Ramp
        // -------------------------
        $display("Testing RAMP...");
        for (k = 0; k < 50; k = k + 1) begin
            x_in = k * 50;
            #20;
        end

        // -------------------------
        // MODE SWITCH
        // -------------------------
        $display("Switching to HPF...");
        mode = 2'b01;
        repeat(50) begin
            x_in = $random;
            #20;
        end

        $display("Switching to BPF...");
        mode = 2'b10;
        repeat(50) begin
            x_in = $random;
            #20;
        end

        // -------------------------
        // FINAL RESULT
        // -------------------------
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("ERRORS FOUND: %d", errors);

        $stop;
    end

endmodule
