module ProgCounter_tb;

reg Clk;
reg Reset;
reg PCenable;
reg PCupdate;
reg [11:0] Address;

wire [11:0] PC;

ProgCounter uut (
    .Clk(Clk),
    .Reset(Reset),
    .PCenable(PCenable),
    .PCupdate(PCupdate),
    .Address(Address),
    .PC(PC)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("ProgCounter.vcd");
    $dumpvars(0, tb_ProgCounter);

    $display("Time\tPC\tEnable\tUpdate\tAddress");
    $monitor("%0t\t%h\t%b\t%b\t%h",
        $time, PC, PCenable, PCupdate, Address);

    Clk = 0;
    Reset = 1;
    PCenable = 0;
    PCupdate = 0;
    Address = 12'h000;

    #10 Reset = 0;

    #10 PCenable = 1;
    #50;

    #10 PCenable = 0; PCupdate = 1; Address = 12'h123;
    #10 PCupdate = 0;

    #10 PCenable = 1;
    #30;

    #10 PCenable = 1; PCupdate = 1; Address = 12'h3FF;
    #10 PCupdate = 0;

    #20;

    #10 Reset = 1;
    #10 Reset = 0;

    #30 $finish;
end

endmodule