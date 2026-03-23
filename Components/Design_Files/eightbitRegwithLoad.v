module eightbitRegwithLoad(
    input Clk,
    input Reset,
    input load,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'h00;
        end else if (load) begin
            Dataout <= Datain;
        end
    end
endmodule