module SRAM256_tb;

reg Clk;
reg Reset;
reg SRAMRead;
reg SRAMWrite;
reg [7:0] Address;
reg [7:0] Datain;
wire [7:0] Dataout;

SRAM256 uut (
    .Clk(Clk),
    .Reset(Reset),
    .Address(Address),
    .SRAMRead(SRAMRead),
    .SRAMWrite(SRAMWrite),
    .Datain(Datain),
    .Dataout(Dataout)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("SRAM256.vcd");
    $dumpvars(0, tb_SRAM256);

    $display("Time\tW\tR\tAddr\tDin\tDout");
    $monitor("%0t\t%b\t%b\t%0d\t%h\t%h",
        $time, SRAMWrite, SRAMRead, Address, Datain, Dataout);

    Clk = 0;
    Reset = 1;
    SRAMRead = 0;
    SRAMWrite = 0;
    Address = 0;
    Datain = 0;

    #10 Reset = 0;

    #10 SRAMWrite = 1; Address = 5; Datain = 8'hAA;
    #10 Address = 10; Datain = 8'hBB;
    #10 SRAMWrite = 0;

    #10 SRAMRead = 1; Address = 5;
    #10 Address = 10;
    #10 SRAMRead = 0;

    #10 SRAMWrite = 1; Address = 20; Datain = 8'hCC;
    #10 SRAMWrite = 0;

    #10 SRAMRead = 1; Address = 20;
    #10 SRAMRead = 0;

    #20 $finish;
end

endmodule