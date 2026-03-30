`timescale 1ns / 1ps

module processor_tb;
    reg Clk;
    reg Reset; 
    reg [7:0] InpExtWorld1;
    reg [7:0] InpExtWorld2;
    reg [7:0] InpExtWorld3;
    reg [7:0] InpExtWorld4;


    wire [7:0] OutExtWorld1;
    wire [7:0] OutExtWorld2;
    wire [7:0] OutExtWorld3;
    wire [7:0] OutExtWorld4;

    processor uut (
        .Clk(Clk), 
        .Reset(Reset), 
        .InpExtWorld1(InpExtWorld1), 
        .InpExtWorld2(InpExtWorld2), 
        .InpExtWorld3(InpExtWorld3), 
        .InpExtWorld4(InpExtWorld4), 
        .OutExtWorld1(OutExtWorld1), 
        .OutExtWorld2(OutExtWorld2), 
        .OutExtWorld3(OutExtWorld3), 
        .OutExtWorld4(OutExtWorld4)
    );

    always #5 Clk = ~Clk;

    initial begin
        Clk = 0;
        Reset = 1;
        
        
        InpExtWorld1 = 8'hAA; 
        InpExtWorld2 = 8'h55; 
        InpExtWorld3 = 8'h0F; 
        InpExtWorld4 = 8'hF0; 
        
        $dumpfile("wave.vcd");
        $dumpvars(0, processor_tb);

        #20;
        
        Reset = 0;
        #2000;
        
        
        $display("Simulation complete. Check wave.vcd for details.");
        $finish;
    end

    initial begin
        $display("Time | PC   | Opcode | T-States | ALU Z C (Saves)");
        $display("-------------------------------------------------");
        
        
        $monitor("%4t | %h  |   %h   |  %b%b%b%b%b   |  %b  %b %b", 
                 $time, 
                 uut.PC, 
                 uut.Opcode, 
                 uut.T0, uut.T1, uut.T2, uut.T3, uut.T4,
                 uut.ALUSave, uut.ZflagSave, uut.CflagSave);
    end

endmodule