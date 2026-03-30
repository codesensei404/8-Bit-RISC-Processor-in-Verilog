`timescale 1ns / 1ps

module processor_tb;

    // Inputs to the processor
    reg Clk;
    reg Reset;
    reg [7:0] InpExtWorld1;
    reg [7:0] InpExtWorld2;
    reg [7:0] InpExtWorld3;
    reg [7:0] InpExtWorld4;

    // Outputs from the processor
    wire [7:0] OutExtWorld1;
    wire [7:0] OutExtWorld2;
    wire [7:0] OutExtWorld3;
    wire [7:0] OutExtWorld4;

    // Instantiate the Unit Under Test (UUT)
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

    // Clock Generation: 10ns period (100 MHz)
    always #5 Clk = ~Clk;

    initial begin
        // Initialize Inputs
        Clk = 0;
        Reset = 1;
        
        // Provide some dummy data for the input ports to read
        InpExtWorld1 = 8'hAA; // 10101010
        InpExtWorld2 = 8'h55; // 01010101
        InpExtWorld3 = 8'h0F; // 00001111
        InpExtWorld4 = 8'hF0; // 11110000

        // Create a VCD file for waveform viewing (GTKWave)
        $dumpfile("processor_waveforms.vcd");
        // Dump all variables in the testbench and UUT
        $dumpvars(0, processor_tb);

        // Wait 20 ns for global reset to finish
        #20;
        
        // De-assert Reset to start the processor
        Reset = 0;
        
        // Let the processor run for a while
        // Adjust this time based on how long your program takes to execute
        #2000;
        
        // End simulation
        $display("Simulation complete. Check processor_waveforms.vcd for details.");
        $finish;
    end

    // Optional: Monitor key signals in the console
    initial begin
        // Print header
        $display("Time | PC   | Opcode | T-State");
        $display("------------------------------");
        
        // Monitor changes to the Program Counter
        $monitor("%4t | %h  |   %h   | %b%b%b%b%b", 
                 $time, 
                 uut.PC, 
                 uut.Opcode, 
                 uut.T0, uut.T1, uut.T2, uut.T3, uut.T4);
    end

endmodule