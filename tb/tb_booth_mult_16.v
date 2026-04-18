module tb_booth_mult_16;
    reg signed [15:0] A, B;
    wire signed [39:0] P;
    reg signed [39:0] expected_P; // Internal register for verification
    integer i;

    // Instantiate your Booth Multiplier
    booth_mul_csa uut (.A(A), .B(B), .P(P));

    initial begin
        $display("Time\t A \t B \t Actual P \t Expected P \t Status");
        $display("-------------------------------------------------------------------------");
        run_test(25, 4);
        run_test(-12, 7);
        run_test(-15, -3);

        run_test(0, 1234);      // Zero
        run_test(1, -1);        // Unit
        run_test(32767, 1);     // Max Positive
        run_test(-32768, 1);    // Max Negative
        run_test(32767, 32767); // Max Positive Square
        run_test(-32768, -32768);// Max Negative Square (1,073,741,824)

        for (i = 0; i < 5; i = i + 1) begin
            run_test($random, $random);
        end
        $display("-------------------------------------------------------------------------");
        $display("Simulation Finished.");
        $finish;
    end

    task run_test(input signed [15:0] test_A, input signed [15:0] test_B);
        begin
            A = test_A;
            B = test_B;
            expected_P = $signed(A) * $signed(B); 
            
            #10; // Wait for logic to settle
            if (P === expected_P) begin
                $display("%0t\t%d\t%d\t%d\t%d\t [PASS]", $time, A, B, P, expected_P);
            end else begin
                $display("%0t\t%d\t%d\t%d\t%d\t [*** ERROR ***]", $time, A, B, P, expected_P);
            end
        end
    endtask

endmodule
