module ControlLogic_tb;

reg Clk;
reg Reset;
reg T1, T2, T3, T4;
reg Zflag;
reg Cflag;
reg [7:0] Opcode;

wire PCupdate;
wire SRAMRead;
wire SRAMWrite;
wire StackRead;
wire StackWrite;
wire ALUSave;
wire ZflagSave;
wire CflagSave;
wire INportRead;
wire OUTportWrite;
wire RegFileRead;
wire RegFileWrite;

ControlLogic uut (
    .Clk(Clk),
    .Reset(Reset),
    .T1(T1),
    .T2(T2),
    .T3(T3),
    .T4(T4),
    .Zflag(Zflag),
    .Cflag(Cflag),
    .Opcode(Opcode),
    .PCupdate(PCupdate),
    .SRAMRead(SRAMRead),
    .SRAMWrite(SRAMWrite),
    .StackRead(StackRead),
    .StackWrite(StackWrite),
    .ALUSave(ALUSave),
    .ZflagSave(ZflagSave),
    .CflagSave(CflagSave),
    .INportRead(INportRead),
    .OUTportWrite(OUTportWrite),
    .RegFileRead(RegFileRead),
    .RegFileWrite(RegFileWrite)
);

always #5 Clk = ~Clk;

initial begin
    Clk = 0;
    Reset = 1;
    T1 = 0; T2 = 0; T3 = 0; T4 = 0;
    Zflag = 0; Cflag = 0;
    Opcode = 8'h00;

    $dumpfile("ControlLogic.vcd");
    $dumpvars(0, tb_ControlLogic);

    #10 Reset = 0;

    Opcode = 8'h01;
    #10 T1=1; #10 T1=0;
    #10 T2=1; #10 T2=0;
    #10 T4=1; #10 T4=0;

    Opcode = 8'h30;
    #10 T3=1; #10 T3=0;
    #10 T4=1; #10 T4=0;

    Opcode = 8'h31;
    #10 T1=1; #10 T1=0;
    #10 T3=1; #10 T3=0;

    Opcode = 8'h32;
    #10 T1=1; #10 T1=0;
    #10 T3=1; #10 T3=0;

    Opcode = 8'h33;
    #10 T3=1; #10 T3=0;
    #10 T4=1; #10 T4=0;

    Opcode = 8'h34;
    #10 T3=1; #10 T3=0;
    #10 T4=1; #10 T4=0;

    Opcode = 8'h35;
    #10 T1=1; #10 T1=0;
    #10 T3=1; #10 T3=0;

    Opcode = 8'h36;
    #10 T4=1; #10 T4=0;

    Opcode = 8'h37;
    Zflag = 1;
    #10 T4=1; #10 T4=0;
    Zflag = 0;

    Opcode = 8'h38;
    Cflag = 1;
    #10 T4=1; #10 T4=0;
    Cflag = 0;

    Opcode = 8'h39;
    #10 T1=1; #10 T1=0;
    #10 T2=1; #10 T2=0;
    #10 T3=1; #10 T3=0;
    #10 T4=1; #10 T4=0;

    #50 $finish;
end

endmodule