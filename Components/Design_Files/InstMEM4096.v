module InstMEM4096(
    input Clk,
    input Reset,
    input [11:0] Address,
    input InstRead,
    output reg [31:0] Dataout,
    output [7:0] Opcode,
    output [3:0] Destin,
    output [3:0] Source1,
    output [3:0] Source2,
    output [3:0] Source3,
    output [11:0] ADDR,
    output [7:0] ImmData,
    output [3:0] ADDR4
);

    reg [31:0] instmemory [0:4095];

    initial begin
        $readmemb("program.bin", instmemory);
    end

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 32'b0;
        end else if (InstRead) begin
            Dataout <= instmemory[Address];
        end
    end

    assign Opcode = Dataout[31:24];
    assign Destin = Dataout[23:20];
    assign Source1 = Dataout[19:16];
    assign Source2 = Dataout[15:12];
    assign ADDR = Dataout[11:0];
    assign ImmData = Dataout[7:0];
    assign Source3 = Dataout[3:0];
    assign ADDR4 = Dataout[3:0];

endmodule