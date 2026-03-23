module MUX4to1_8bit_tb;

reg [7:0] in0, in1, in2, in3;
reg [1:0] sel;
wire [7:0] out;

MUX4to1_8bit uut (
    .in0(in0),
    .in1(in1),
    .in2(in2),
    .in3(in3),
    .sel(sel),
    .out(out)
);

initial begin
    $dumpfile("MUX4to1_8bit.vcd");
    $dumpvars(0, tb_MUX4to1_8bit);

    $display("Time\tsel\tout");
    $monitor("%0t\t%b\t%h", $time, sel, out);

    in0 = 8'h11;
    in1 = 8'h22;
    in2 = 8'h33;
    in3 = 8'h44;

    sel = 2'b00;
    #10 sel = 2'b01;
    #10 sel = 2'b10;
    #10 sel = 2'b11;
    #10 sel = 2'b00;

    #20 $finish;
end

endmodule