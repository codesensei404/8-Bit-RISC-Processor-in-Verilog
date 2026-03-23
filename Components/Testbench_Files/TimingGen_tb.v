module TimingGen_tb;

reg Clk;
reg Reset;

wire T0, T1, T2, T3, T4;

TimingGen uut (
    .Clk(Clk),
    .Reset(Reset),
    .T0(T0),
    .T1(T1),
    .T2(T2),
    .T3(T3),
    .T4(T4)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("TimingGen.vcd");
    $dumpvars(0, tb_TimingGen);

    $display("Time\tT0 T1 T2 T3 T4");
    $monitor("%0t\t%b  %b  %b  %b  %b",
        $time, T0, T1, T2, T3, T4);

    Clk = 0;
    Reset = 1;

    #10 Reset = 0;

    #100;

    #10 Reset = 1;
    #10 Reset = 0;

    #50 $finish;
end

endmodule