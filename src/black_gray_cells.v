module black_cell (
    input  wire Gk, Pk,
    input  wire Gj, Pj,
    output wire Gout, Pout
);
    assign Gout = Gk | (Pk & Gj);
    assign Pout = Pk & Pj;
endmodule

module gray_cell (
    input  wire Gk, Pk,
    input  wire Gj,
    output wire Gout
);
    assign Gout = Gk | (Pk & Gj);
endmodule











