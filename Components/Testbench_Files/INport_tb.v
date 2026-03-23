module INport_tb;

reg Clk;
reg Reset;
reg INportRead;
reg [7:0] InpExtWorld1;
reg [7:0] InpExtWorld2;
reg [7:0] InpExtWorld3;
reg [7:0] InpExtWorld4;
reg [3:0] Address;

wire [7:0] Dataout;

INport uut (
    .Clk(Clk),
    .Reset(Reset),
    .INportRead(INportRead),
    .InpExtWorld1(InpExtWorld1),
    .InpExtWorld2(InpExtWorld2),
    .InpExtWorld3(InpExtWorld3),
    .InpExtWorld4(InpExtWorld4),
    .Address(Address),
    .Dataout(Dataout)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("INport.vcd");
    $dumpvars(0, tb_INport);

    $display("Time\tAddr\tRead\tDataout");
    $monitor("%0t\t%h\t%b\t%h",
        $time, Address, INportRead, Dataout);

    Clk = 0;
    Reset = 1;
    INportRead = 0;

    InpExtWorld1 = 8'h11;
    InpExtWorld2 = 8'h22;
    InpExtWorld3 = 8'h33;
    InpExtWorld4 = 8'h44;

    #10 Reset = 0;

    #10 Address = 4'd0; INportRead = 1;
    #10 Address = 4'd1;
    #10 Address = 4'd2;
    #10 Address = 4'd3;

    #10 Address = 4'd4;

    #10 INportRead = 0;

    #10 Address = 4'd1;

    #10 INportRead = 1;

    #20 $finish;
end

endmodule