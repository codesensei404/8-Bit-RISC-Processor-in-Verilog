`timescale 1ns/1ps

module eightbitRegwithload_tb;

    reg clk;
    reg reset;
    reg load;
    reg [7:0] Datain;
    wire [7:0] Dataout;

    eightbitRegwithload uut(
        .clk(clk),
        .reset(reset),
        .load(load),
        .Datain(Datain),
        .Dataout(Dataout)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, eightbitRegwithload_tb);
    end

    initial begin
        clk = 0;
        reset = 1;
        load = 0;
        Datain = 8'h00;

        #15;
        reset = 0;

        Datain = 8'hAA;
        load = 1;
        #10;

        load = 0;
        Datain = 8'hBB;
        #10;

        load = 1;
        #10;

        reset = 1;
        #10;

        $finish;
    end

    initial begin
        $monitor("Time=%0t | Reset=%b | Load=%b | Datain=%h | Dataout=%h" , $time, reset, load, Datain, Dataout);
    end

endmodule