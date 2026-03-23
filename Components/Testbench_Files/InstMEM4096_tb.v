module InstMEM4096_tb;

reg Clk;
reg Reset;
reg InstRead;
reg [11:0] Address;

wire [31:0] Dataout;
wire [7:0] Opcode;
wire [3:0] Destin, Source1, Source2, Source3;
wire [11:0] ADDR;
wire [7:0] ImmData;
wire [3:0] ADDR4;

InstMEM4096 uut (
    .Clk(Clk),
    .Reset(Reset),
    .Address(Address),
    .InstRead(InstRead),
    .Dataout(Dataout),
    .Opcode(Opcode),
    .Destin(Destin),
    .Source1(Source1),
    .Source2(Source2),
    .Source3(Source3),
    .ADDR(ADDR),
    .ImmData(ImmData),
    .ADDR4(ADDR4)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("InstMEM4096.vcd");
    $dumpvars(0, tb_InstMEM4096);

    $display("Time\tAddr\tRead\tOpcode\tDest\tS1\tS2\tImm\tDataout");
    $monitor("%0t\t%0d\t%b\t%h\t%0d\t%0d\t%0d\t%h\t%h",
        $time, Address, InstRead, Opcode, Destin, Source1, Source2, ImmData, Dataout);

    Clk = 0;
    Reset = 1;
    InstRead = 0;
    Address = 0;

    #10 Reset = 0;

    #10 InstRead = 1; Address = 0;
    #10 Address = 1;
    #10 Address = 2;
    #10 Address = 3;

    #10 InstRead = 0;

    #20 $finish;
end

endmodule