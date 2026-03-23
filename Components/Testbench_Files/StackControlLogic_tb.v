module StackControlLogic_tb;

reg StackRead;
reg StackWrite;
reg [7:0] SP;

wire [1:0] safe_op;
wire sp_load;
wire safe_sram_write;
wire safe_sram_read;
wire [7:0] sp_plus;
wire [7:0] sp_minus;

StackControlLogic uut (
    .StackRead(StackRead),
    .StackWrite(StackWrite),
    .SP(SP),
    .safe_op(safe_op),
    .sp_load(sp_load),
    .safe_sram_write(safe_sram_write),
    .safe_sram_read(safe_sram_read),
    .sp_plus(sp_plus),
    .sp_minus(sp_minus)
);

initial begin
    $dumpfile("StackControlLogic.vcd");
    $dumpvars(0, tb_StackControlLogic);

    $display("Time\tR\tW\tSP\tsafe_op\tload\tWr\tRd\tSP+1\tSP-1");
    $monitor("%0t\t%b\t%b\t%h\t%b\t%b\t%b\t%b\t%h\t%h",
        $time, StackRead, StackWrite, SP, safe_op, sp_load, safe_sram_write, safe_sram_read, sp_plus, sp_minus);

    StackRead = 0;
    StackWrite = 0;
    SP = 8'h00;

    #10 StackWrite = 1; SP = 8'h10;
    #10 StackWrite = 0;

    #10 StackRead = 1; SP = 8'h10;
    #10 StackRead = 0;

    #10 StackWrite = 1; SP = 8'hFF;
    #10 StackWrite = 0;

    #10 StackRead = 1; SP = 8'h00;
    #10 StackRead = 0;

    #10 StackRead = 1; StackWrite = 1; SP = 8'h20;
    #10 StackRead = 0; StackWrite = 0;

    #10 SP = 8'hFE; StackWrite = 1;
    #10 StackWrite = 0;

    #10 SP = 8'h01; StackRead = 1;
    #10 StackRead = 0;

    #20 $finish;
end

endmodule