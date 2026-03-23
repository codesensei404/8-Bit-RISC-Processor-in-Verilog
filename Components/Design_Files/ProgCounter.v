module ProgCounter(
    input Clk,
    input Reset,
    input PCenable,
    input PCupdate,
    input [11:0] Address,
    output reg [11:0] PC
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            PC <= 12'b0;
        end else if (PCupdate) begin
            PC <= Address;
        end else if (PCenable) begin
            PC <= PC + 1;
        end
    end

endmodule