module TimingGen(
    input Clk,
    input Reset,
    output reg T0,
    output reg T1,
    output reg T2,
    output reg T3,
    output reg T4
);


    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            T0 <= 1'b1;
            T1 <= 1'b0;
            T2 <= 1'b0;
            T3 <= 1'b0;
            T4 <= 1'b0;
        end else begin
            
            T0 <= T4;
            T1 <= T0;
            T2 <= T1;
            T3 <= T2;
            T4 <= T3;
        end
    end

endmodule