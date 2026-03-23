module SRAM256(
    input Clk,
    input Reset,
    input [7:0] Address,
    input SRAMRead,
    input SRAMWrite,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    reg [7:0] datamemsmall [0:255];
    integer i;

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'b00000000;
            for (i = 0; i < 256; i = i + 1) begin
                datamemsmall[i] <= 8'b00000000;
            end
        end else begin
            if (SRAMWrite) begin
                datamemsmall[Address] <= Datain;
            end else if (SRAMRead) begin
                Dataout <= datamemsmall[Address];
            end
        end
    end

endmodule