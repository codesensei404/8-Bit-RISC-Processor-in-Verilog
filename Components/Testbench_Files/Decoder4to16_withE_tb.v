module Decoder4to16_withE_tb;

reg enable;
reg [3:0] sel;
wire [15:0] out;

Decoder4to16_withE uut (
    .enable(enable),
    .sel(sel),
    .out(out)
);

initial begin
    $dumpfile("Decoder4to16_withE.vcd");
    $dumpvars(0, tb_Decoder4to16_withE);

    $display("Time\tenable\tsel\tout");
    $monitor("%0t\t%b\t%0d\t%b", $time, enable, sel, out);

    enable = 0;
    sel = 0;

    #10 enable = 1; sel = 0;
    #10 sel = 1;
    #10 sel = 5;
    #10 sel = 10;
    #10 sel = 15;
    #10 enable = 0;
    #10 enable = 1; sel = 3;

    #20 $finish;
end

endmodule