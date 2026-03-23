module Stack256_tb;

reg Clk;
reg Reset;
reg StackRead;
reg StackWrite;
reg [7:0] Datain;
wire [7:0] Dataout;

Stack256 uut (
    .Clk(Clk),
    .Reset(Reset),
    .StackRead(StackRead),
    .StackWrite(StackWrite),
    .Datain(Datain),
    .Dataout(Dataout)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("Stack256.vcd");
    $dumpvars(0, tb_Stack256);

    $display("Time\tW\tR\tDin\tDout");
    $monitor("%0t\t%b\t%b\t%h\t%h",
        $time, StackWrite, StackRead, Datain, Dataout);

    Clk = 0;
    Reset = 1;
    StackRead = 0;
    StackWrite = 0;
    Datain = 0;

    #10 Reset = 0;

    #10 StackWrite = 1; Datain = 8'h11;
    #10 Datain = 8'h22;
    #10 Datain = 8'h33;
    #10 StackWrite = 0;

    #10 StackRead = 1;
    #10 StackRead = 1;
    #10 StackRead = 1;
    #10 StackRead = 0;

    #10 StackWrite = 1; Datain = 8'hAA;
    #10 StackWrite = 0;

    #10 StackRead = 1;
    #10 StackRead = 0;

    #10 StackWrite = 1; Datain = 8'hFF;
    #10 StackWrite = 0;

    #10 StackWrite = 1; Datain = 8'hEE;
    #10 StackWrite = 0;

    #10 StackRead = 1;
    #10 StackRead = 0;

    #10 StackRead = 1;
    #10 StackRead = 0;

    #20 $finish;
end

endmodule