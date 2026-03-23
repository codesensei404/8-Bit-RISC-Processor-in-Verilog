module SRAM4096(
    input Clk,
    input Reset,
    input [11:0] Address,
    input SRAMRead,
    input SRAMWrite,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    reg [7:0] datamemlarge [0:4095];
    integer i;

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'b00000000;
            for (i = 0; i < 4096; i = i + 1) begin
                datamemlarge[i] <= 8'b00000000;
            end
        end else begin
            if (SRAMWrite) begin
                datamemlarge[Address] <= Datain;
            end else if (SRAMRead) begin
                Dataout <= datamemlarge[Address];
            end
        end
    end

endmodule