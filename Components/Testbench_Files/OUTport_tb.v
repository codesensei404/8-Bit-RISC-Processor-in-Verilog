module OUTport_tb;

reg Clk;
reg Reset;
reg [3:0] Address;
reg [7:0] Datain;
reg OUTportWrite;

wire [7:0] OutExtWorld1;
wire [7:0] OutExtWorld2;
wire [7:0] OutExtWorld3;
wire [7:0] OutExtWorld4;

OUTport uut (
    .Clk(Clk),
    .Reset(Reset),
    .Address(Address),
    .Datain(Datain),
    .OUTportWrite(OUTportWrite),
    .OutExtWorld1(OutExtWorld1),
    .OutExtWorld2(OutExtWorld2),
    .OutExtWorld3(OutExtWorld3),
    .OutExtWorld4(OutExtWorld4)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("OUTport.vcd");
    $dumpvars(0, tb_OUTport);

    $display("Time\tAddr\tWrite\tData\tOut1\tOut2\tOut3\tOut4");
    $monitor("%0t\t%h\t%b\t%h\t%h\t%h\t%h\t%h",
        $time, Address, OUTportWrite, Datain,
        OutExtWorld1, OutExtWorld2, OutExtWorld3, OutExtWorld4);

    Clk = 0;
    Reset = 1;
    OUTportWrite = 0;
    Address = 0;
    Datain = 8'h00;

    #10 Reset = 0;

    #10 Address = 4'd0; Datain = 8'h11; OUTportWrite = 1;
    #10 Address = 4'd1; Datain = 8'h22;
    #10 Address = 4'd2; Datain = 8'h33;
    #10 Address = 4'd3; Datain = 8'h44;

    #10 OUTportWrite = 0;

    #10 Address = 4'd0; Datain = 8'hAA;
    #10 OUTportWrite = 1;

    #10 Address = 4'd5; Datain = 8'hFF;

    #20 $finish;
end

endmodule