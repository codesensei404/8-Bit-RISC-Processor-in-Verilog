module RegisterFile_tb;

reg Clk;
reg Reset;
reg RegFileRead;
reg RegFileWrite;
reg [7:0] Datain;
reg [3:0] Source1, Source2, Source3, Destin;

wire [7:0] Dataout1, Dataout2, Dataout3;

RegisterFile uut (
    .Clk(Clk),
    .Reset(Reset),
    .RegFileRead(RegFileRead),
    .RegFileWrite(RegFileWrite),
    .Datain(Datain),
    .Source1(Source1),
    .Source2(Source2),
    .Source3(Source3),
    .Destin(Destin),
    .Dataout1(Dataout1),
    .Dataout2(Dataout2),
    .Dataout3(Dataout3)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("RegisterFile.vcd");
    $dumpvars(0, tb_RegisterFile);

    $display("Time\tW\tR\tDest\tS1\tS2\tS3\tDin\tDout1\tDout2\tDout3");
    $monitor("%0t\t%b\t%b\t%0d\t%0d\t%0d\t%0d\t%h\t%h\t%h\t%h",
        $time, RegFileWrite, RegFileRead, Destin, Source1, Source2, Source3, Datain, Dataout1, Dataout2, Dataout3);

    Clk = 0;
    Reset = 1;
    RegFileRead = 0;
    RegFileWrite = 0;
    Datain = 0;
    Source1 = 0;
    Source2 = 0;
    Source3 = 0;
    Destin = 0;

    #10 Reset = 0;

    #10 RegFileWrite = 1; Destin = 1; Datain = 8'hAA;
    #10 Destin = 2; Datain = 8'hBB;
    #10 Destin = 3; Datain = 8'hCC;
    #10 RegFileWrite = 0;

    #10 Source1 = 1; Source2 = 2; Source3 = 3; RegFileRead = 1;
    #10 RegFileRead = 0;

    #10 Source1 = 2; Source2 = 3; Source3 = 1; RegFileRead = 1;
    #10 RegFileRead = 0;

    #20 $finish;
end

endmodule