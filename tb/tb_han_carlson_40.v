module tb_han_carlson_40;
    reg [39:0] A, B;
    reg Cin;
    wire [39:0] Sum;
    wire Cout;
    
    // Simple Golden Model to fix the 'XXXXX' issue
    wire [40:0] expected = A + B + Cin;
    wire [39:0] exp_sum  = expected[39:0];
    wire exp_cout = expected[40];

    integer i;

    han_carlson_40 uut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));

    initial begin
        // --- Manual Case ---
        A = 40'h81_12153524; B = 40'h63_8484D609; Cin = 1; #10;

        // --- Edge Cases ---
        A = 0; B = 0; Cin = 0; #10;                       // All Zeros
        A = 40'hFFFFFFFFFF; B = 40'hFFFFFFFFFF; Cin = 1; #10; // Max Carry
        A = 40'hAAAAAAAAAA; B = 40'h5555555555; Cin = 0; #10; // Checkerboard
        A = 40'hFFFFFFFFFF; B = 0; Cin = 1; #10;              // Boundary

        // --- 5 Random Cases ---
        repeat(5) begin
            A = {$random, $random}; 
            B = {$random, $random};
            Cin = $random % 2;
            #10;
        end

        $finish;
    end
endmodule







