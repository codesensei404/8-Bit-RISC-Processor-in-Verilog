module processor(
    input Clk,
    input Reset, 
    input [7:0] InpExtWorld1,
    input [7:0] InpExtWorld2,
    input [7:0] InpExtWorld3,
    input [7:0] InpExtWorld4,
    output [7:0] OutExtWorld1,
    output [7:0] OutExtWorld2, 
    output [7:0] OutExtWorld3,
    output [7:0] OutExtWorld4
);

    wire T0, T1, T2, T3, T4;
    
    // Control Signals Wires
    wire InstRead, PCenable, PCupdate;
    wire SRAMRead, SRAMWrite;
    wire StackRead, StackWrite;
    wire ALUSave, ZflagSave, CflagSave;
    wire INportRead, OUTportWrite;
    wire RegFileRead, RegFileWrite;
    wire [1:0] WBsel;
    
    // Instruction Breakdown Wires
    wire [31:0] Inst_Dataout;
    wire [7:0] Opcode;
    wire [3:0] Destin, Source1, Source2, Source3, ADDR4;
    wire [11:0] ADDR;
    wire [7:0] ImmData;
    
    // Datapath Data Wires
    wire [11:0] PC;
    wire [7:0] WB_out;
    wire [7:0] RF_Dataout1, RF_Dataout2, RF_Dataout3;
    wire [7:0] ALUout, ALUout2;
    wire Zflag, Cflag;
    
    // Memory and Port Wires
    wire [7:0] SRAM_out;
    wire [7:0] Stack_out;
    wire [7:0] Inport_out;


    // =========================================================
    // FIX 1 (POP + RET): Latch Stack_out on T3 posedge.
    //
    // Stack256 uses a combinational SRAM read. After the T3
    // clock edge, the SP register has already decremented, so
    // Stack_out changes to an invalid address before T4 arrives.
    // Latching on T3 captures the correct data while SP is still
    // pointing at the right location, and holds it stable through
    // the T4 write-back and PC-update stages.
    // =========================================================
    reg [7:0] stack_out_latched;
    always @(posedge Clk or posedge Reset) begin
        if (Reset)
            stack_out_latched <= 8'h00;
        else if (StackRead)
            stack_out_latched <= Stack_out;
    end


    // --- MUX and Routing Logic ---

    // 1. Multiplexing Memory Outputs (SRAM vs Stack) for WriteBack.
    //    FIX 1 (cont.): Use stack_out_latched instead of Stack_out so
    //    that POP writeback gets the data captured at T3, not stale T4 data.
    wire [7:0] combined_mem_out;
    assign combined_mem_out = (Opcode == 8'h26) ? stack_out_latched : SRAM_out;

    // 2. Multiplexing Stack Write Data.
    //    FIX 2 (CALL): CALL must push the return address (current PC, which
    //    equals the address of the instruction after CALL because the PC
    //    already incremented during IF at T0). Previously this pushed
    //    RF_Dataout1 (a register), losing the return address entirely.
    wire [7:0] stack_write_data;
    assign stack_write_data = (Opcode == 8'h27) ? ALUout2      // MULT: push high byte
                            : (Opcode == 8'h23) ? PC[7:0]      // CALL: push return addr
                            :                     RF_Dataout1; // PUSH: push register

    // 3. FIX 3 (MOVI): Operand1 MUX.
    //    For MOVI (8'h11), ImmData must enter the ALU as Operand1
    //    so that the ALU computes ImmData + 0x00 and latches the
    //    result into ALUout. Previously Operand1 was always RF_Dataout1,
    //    so ImmData never reached the ALU at all.
    wire [7:0] alu_operand1_in;
    assign alu_operand1_in = (Opcode == 8'h11) ? ImmData : RF_Dataout1;

    // 4. Operand2 MUX Logic.
    //    FIX 3 (cont.): For MOVI, force Operand2 = 0x00 so the ALU
    //    computes ImmData + 0x00 = ImmData, giving a clean passthrough.
    //    Existing immediate ops (ADDI, SUBI, CMPI, ANDI, ORI, EXORI)
    //    still route ImmData as Operand2 as before.
    wire is_imm_op = (Opcode == 8'h02 || Opcode == 8'h05 || Opcode == 8'h08 || 
                      Opcode == 8'h0A || Opcode == 8'h0C || Opcode == 8'h0E);
    wire [7:0] alu_operand2_in;
    assign alu_operand2_in = (Opcode == 8'h11) ? 8'h00       // MOVI: force 0
                           : is_imm_op          ? ImmData     // IMM ops: use ImmData
                           :                      RF_Dataout2; // default: register

    // 5. SRAM Address and Data MUX Logic (LOADI / STOREI)
    wire [11:0] XP = {RF_Dataout1[3:0], RF_Dataout2[7:0]};
    wire is_xpointer_op = (Opcode == 8'h15 || Opcode == 8'h17);
    wire [11:0] sram_addr_in = is_xpointer_op ? XP   : ADDR;
    wire [7:0]  sram_data_in = (Opcode == 8'h17) ? RF_Dataout3 : RF_Dataout1;

    // 6. FIX 4 (RET): PC next-value selection.
    //    RET (8'h24) must reload PC from the stack. Use stack_out_latched
    //    (captured at T3 posedge) so PCupdate in T4 gets the correct value.
    //    Previously Stack_out was used directly, which is combinationally
    //    invalid after the T3 clock edge updates SP.
    wire [11:0] pc_next_val;
    assign pc_next_val = (Opcode == 8'h24) ? {4'b0000, stack_out_latched}
                       :                      ADDR;


    // --- Module Instances ---

    // 1. Timing Generator
    TimingGen timer (
        .Clk(Clk),
        .Reset(Reset),
        .T0(T0), .T1(T1), .T2(T2), .T3(T3), .T4(T4)
    );

    // 2. Program Counter
    ProgCounter pc_unit (
        .Clk(Clk),
        .Reset(Reset),
        .PCenable(PCenable),
        .PCupdate(PCupdate),
        .Address(pc_next_val),
        .PC(PC)
    );

    // 3. Instruction Memory
    InstMEM4096 inst_mem (
        .Clk(Clk),
        .Reset(Reset),
        .Address(PC),
        .InstRead(InstRead),
        .Dataout(Inst_Dataout),
        .Opcode(Opcode),
        .Destin(Destin),
        .Source1(Source1),
        .Source2(Source2),
        .Source3(Source3),
        .ADDR(ADDR),
        .ImmData(ImmData),
        .ADDR4(ADDR4)
    );

    // 4. Control Logic
    ControlLogic ctrl_unit (
        .Clk(Clk),
        .Reset(Reset),
        .T0(T0), .T1(T1), .T2(T2), .T3(T3), .T4(T4),
        .Zflag(Zflag),
        .Cflag(Cflag),
        .Opcode(Opcode),
        .InstRead(InstRead),
        .PCenable(PCenable),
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
        .RegFileWrite(RegFileWrite),
        .WBsel(WBsel)
    );

    // 5. Register File
    RegisterFile reg_file (
        .Clk(Clk),
        .Reset(Reset),
        .RegFileRead(RegFileRead),
        .RegFileWrite(RegFileWrite),
        .Datain(WB_out),
        .Source1(Source1),
        .Source2(Source2),
        .Source3(Source3),
        .Destin(Destin),
        .Dataout1(RF_Dataout1),
        .Dataout2(RF_Dataout2),
        .Dataout3(RF_Dataout3)
    );

    // 6. ALU (8-Bit)
    //    FIX 3 (cont.): Now uses alu_operand1_in and alu_operand2_in
    //    instead of raw RF_Dataout1 / RF_Dataout2, so MOVI correctly
    //    feeds ImmData into Operand1 and 0x00 into Operand2.
    ALU8 alu_unit (
        .Clk(Clk),
        .Reset(Reset),
        .Operand1(alu_operand1_in),
        .Operand2(alu_operand2_in),
        .Opcode(Opcode),
        .ALUSave(ALUSave),
        .ZflagSave(ZflagSave),
        .CflagSave(CflagSave),
        .Zflag(Zflag),
        .Cflag(Cflag),
        .ALUout(ALUout),
        .ALUout2(ALUout2)
    );

    // 7. Data Memory (SRAM 4096)
    SRAM4096 data_mem (
        .Clk(Clk),
        .Reset(Reset),
        .Address(sram_addr_in),
        .SRAMRead(SRAMRead),
        .SRAMWrite(SRAMWrite),
        .Datain(sram_data_in),
        .Dataout(SRAM_out)
    );

    // 8. Stack Memory
    Stack256 stack_unit (
        .Clk(Clk),
        .Reset(Reset),
        .StackRead(StackRead),
        .StackWrite(StackWrite),
        .Datain(stack_write_data),
        .Dataout(Stack_out)
    );

    // 9. Input Ports
    INport in_ports (
        .Clk(Clk),
        .Reset(Reset),
        .INportRead(INportRead),
        .InpExtWorld1(InpExtWorld1),
        .InpExtWorld2(InpExtWorld2),
        .InpExtWorld3(InpExtWorld3),
        .InpExtWorld4(InpExtWorld4),
        .Address(ADDR4),
        .Dataout(Inport_out)
    );

    // 10. Output Ports
    OUTport out_ports (
        .Clk(Clk),
        .Reset(Reset),
        .Address(ADDR4),
        .Datain(RF_Dataout1),
        .OUTportWrite(OUTportWrite),
        .OutExtWorld1(OutExtWorld1),
        .OutExtWorld2(OutExtWorld2),
        .OutExtWorld3(OutExtWorld3),
        .OutExtWorld4(OutExtWorld4)
    );

    // 11. WriteBack MUX
    WriteBackMUX wb_mux (
        .alu_out(ALUout),
        .mem_out(combined_mem_out),
        .imm_data(ImmData),
        .inport_data(Inport_out),
        .sel(WBsel),
        .out(WB_out)
    );

endmodule
