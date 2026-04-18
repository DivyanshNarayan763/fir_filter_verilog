module tb_csa;
    reg [39:0] A, B, C;
    wire [39:0] Sum;
    wire [39:0] Carry;
    reg [40:0] expected;
    csa uut (
        .A(A), 
        .B(B), 
        .C(C), 
        .Sum(Sum), 
        .Carry(Carry)
    );
    initial begin
        A = 40'h0; B = 40'h0; C = 40'h0;
        expected = A + B + C; #10;
        A = 40'hFFFFFFFFFF; B = 40'hFFFFFFFFFF; C = 40'hFFFFFFFFFF;
        expected = A + B + C; #10;
        A = 40'hAAAAAAAAAA; B = 40'h5555555555; C = 40'hAAAAAAAAAA;
        expected = A + B + C; #10;
        A = 40'h1; B = 40'h2; C = 40'h4;
        expected = A + B + C; #10;
        A = 40'h1; B = 40'h1; C = 40'h1;
        expected = A + B + C; #10;
        repeat (5) begi
            A = $random; 
            B = $random; 
            C = $random; 
            expected = A + B + C; 
            #10;
        end
        $finish;
    end
endmodule


