module eightbitRegwithload_tb;

reg Clk;
reg Reset;
reg load;
reg [7:0] Datain;
wire [7:0] Dataout;

eightbitRegwithload uut (
    .Clk(Clk),
    .Reset(Reset),
    .load(load),
    .Datain(Datain),
    .Dataout(Dataout)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("eightbitRegwithload.vcd");
    $dumpvars(0, tb_eightbitRegwithload);

    $display("Time\tClk\tReset\tLoad\tDatain\tDataout");
    $monitor("%0t\t%b\t%b\t%b\t%h\t%h", $time, Clk, Reset, load, Datain, Dataout);

    Clk = 0;
    Reset = 1;
    load = 0;
    Datain = 8'h00;

    #10;
    Reset = 0;

    #10;
    load = 1;
    Datain = 8'hAA;

    #10;
    load = 0;
    Datain = 8'h55;

    #10;
    load = 1;
    Datain = 8'hFF;

    #10;
    Reset = 1;

    #10;
    Reset = 0;

    #20;
    $finish;
end

endmodule