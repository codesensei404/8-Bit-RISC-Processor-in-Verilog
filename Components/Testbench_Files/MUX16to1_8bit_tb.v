module MUX16to1_8bit_tb;

reg [7:0] r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15;
reg [3:0] sel;
wire [7:0] out;

MUX16to1_8bit uut (
    .r0(r0), .r1(r1), .r2(r2), .r3(r3),
    .r4(r4), .r5(r5), .r6(r6), .r7(r7),
    .r8(r8), .r9(r9), .r10(r10), .r11(r11),
    .r12(r12), .r13(r13), .r14(r14), .r15(r15),
    .sel(sel),
    .out(out)
);

initial begin
    $dumpfile("MUX16to1_8bit.vcd");
    $dumpvars(0, tb_MUX16to1_8bit);

    $display("Time\tsel\tout");
    $monitor("%0t\t%0d\t%h", $time, sel, out);

    r0=8'h00; r1=8'h11; r2=8'h22; r3=8'h33;
    r4=8'h44; r5=8'h55; r6=8'h66; r7=8'h77;
    r8=8'h88; r9=8'h99; r10=8'hAA; r11=8'hBB;
    r12=8'hCC; r13=8'hDD; r14=8'hEE; r15=8'hFF;

    sel = 0;
    #10 sel = 1;
    #10 sel = 5;
    #10 sel = 10;
    #10 sel = 15;
    #10 sel = 3;

    #20 $finish;
end

endmodule