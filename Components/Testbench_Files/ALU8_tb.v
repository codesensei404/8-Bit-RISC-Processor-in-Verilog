module ALU8_tb;

reg Clk;
reg Reset;
reg [7:0] Operand1;
reg [7:0] Operand2;
reg [7:0] Opcode;
reg ALUSave;
reg ZflagSave;
reg CflagSave;

wire Zflag;
wire Cflag;
wire [7:0] ALUout;
wire [7:0] ALUout2;

ALU8 uut (
    .Clk(Clk),
    .Reset(Reset),
    .Operand1(Operand1),
    .Operand2(Operand2),
    .Opcode(Opcode),
    .ALUSave(ALUSave),
    .ZflagSave(ZflagSave),
    .CflagSave(CflagSave),
    .Zflag(Zflag),
    .Cflag(Cflag),
    .ALUout(ALUout),
    .ALUout2(ALUout2)
);

always #5 Clk = ~Clk;

initial begin
    $dumpfile("ALU8.vcd");
    $dumpvars(0, tb_ALU8);

    $display("Time\tOp\tA\tB\tOut\tOut2\tZ\tC");
    $monitor("%0t\t%h\t%h\t%h\t%h\t%h\t%b\t%b",
        $time, Opcode, Operand1, Operand2, ALUout, ALUout2, Zflag, Cflag);

    Clk = 0;
    Reset = 1;
    ALUSave = 0;
    ZflagSave = 0;
    CflagSave = 0;

    #10 Reset = 0;
    ALUSave = 1; ZflagSave = 1; CflagSave = 1;

    #10 Operand1 = 8'h14; Operand2 = 8'h22; Opcode = 8'h01;
    #10 Operand1 = 8'hFF; Operand2 = 8'h01; Opcode = 8'h01;

    #10 Operand1 = 8'h10; Operand2 = 8'h05; Opcode = 8'h03;

    #10 Operand1 = 8'h20; Operand2 = 8'h10; Opcode = 8'h04;
    #10 Operand1 = 8'h05; Operand2 = 8'h10; Opcode = 8'h04;

    #10 Operand1 = 8'h20; Operand2 = 8'h10; Opcode = 8'h06;
    #10 Operand1 = 8'h00; Operand2 = 8'h01; Opcode = 8'h06;

    #10 Operand1 = 8'hAA; Operand2 = 8'h0F; Opcode = 8'h09;
    #10 Operand1 = 8'hF0; Operand2 = 8'h0F; Opcode = 8'h0B;
    #10 Operand1 = 8'hFF; Operand2 = 8'h0F; Opcode = 8'h0D;

    #10 Operand1 = 8'hFF; Opcode = 8'h0F;
    #10 Operand1 = 8'h00; Opcode = 8'h0F;

    #10 Operand1 = 8'h10; Opcode = 8'h10;
    #10 Operand1 = 8'h00; Opcode = 8'h10;

    #10 Operand1 = 8'h81; Opcode = 8'h18;
    #10 Operand1 = 8'h81; Opcode = 8'h19;

    #10 Operand1 = 8'h81; Opcode = 8'h1A;
    #10 Operand1 = 8'h81; Opcode = 8'h1B;

    #10 Operand1 = 8'h81; Opcode = 8'h1C;

    #10 Operand1 = 8'h81; Opcode = 8'h1D;
    #10 Operand1 = 8'h81; Opcode = 8'h1E;

    #10 Operand1 = 8'h10; Operand2 = 8'h10; Opcode = 8'h27;
    #10 Operand1 = 8'hFF; Operand2 = 8'h02; Opcode = 8'h27;

    #20 $finish;
end

endmodule