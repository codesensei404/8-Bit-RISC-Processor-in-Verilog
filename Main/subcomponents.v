//ALU

module ALU8(
    input Clk,
    input Reset,
    input [7:0] Operand1,
    input [7:0] Operand2,
    input [7:0] Opcode,
    input ALUSave,
    input ZflagSave,
    input CflagSave,
    output reg Zflag,
    output reg Cflag,
    output reg [7:0] ALUout,
    output reg [7:0] ALUout2
);

    reg [7:0] next_ALUout;
    reg [7:0] next_ALUout2;
    reg next_Z;
    reg next_C;
    reg [8:0] temp9;
    reg [15:0] temp16;

    always @(*) begin
        next_ALUout = 8'h00;
        next_ALUout2 = 8'h00;
        next_Z = Zflag;
        next_C = Cflag;
        temp9 = 9'b0;
        temp16 = 16'b0;

        case(Opcode)
            8'h01, 8'h02: begin 
                temp9 = {1'b0, Operand1} + {1'b0, Operand2};
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (temp9[7:0] == 8'h00);
            end
            8'h03: begin 
                temp9 = {1'b0, Operand1} + {1'b0, Operand2} + {8'b0, Cflag};
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (temp9[7:0] == 8'h00);
            end
            8'h04, 8'h05, 8'h07, 8'h08: begin 
                temp9 = {1'b0, Operand1} + {1'b0, ~Operand2} + 9'b0_0000_0001;
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (temp9[7:0] == 8'h00);
            end
            8'h06: begin 
                temp9 = {1'b0, Operand1} + {1'b0, ~Operand2} + {8'b0, Cflag};
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (temp9[7:0] == 8'h00);
            end
            8'h09, 8'h0A: begin 
                next_ALUout = Operand1 & Operand2;
                next_Z = (next_ALUout == 8'h00);
                next_C = 1'b0;
            end
            8'h0B, 8'h0C: begin 
                next_ALUout = Operand1 | Operand2;
                next_Z = (next_ALUout == 8'h00);
                next_C = 1'b0;
            end
            8'h0D, 8'h0E: begin 
                next_ALUout = Operand1 ^ Operand2;
                next_Z = (next_ALUout == 8'h00);
                next_C = 1'b0;
            end
            8'h0F: begin 
                temp9 = {1'b0, Operand1} + 9'b0_0000_0001;
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h10: begin 
                temp9 = {1'b0, Operand1} + 9'b0_1111_1111;
                next_ALUout = temp9[7:0];
                next_C = temp9[8];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h18: begin 
                next_ALUout = {1'b0, Operand1[7:1]};
                next_C = Operand1[0];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h19: begin 
                next_ALUout = {Operand1[7], Operand1[7:1]};
                next_C = Operand1[0];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h1A: begin 
                next_ALUout = {Operand1[6:0], 1'b0};
                next_C = Operand1[7];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h1B: begin 
                next_ALUout = {Operand1[0], Operand1[7:1]};
                next_C = Operand1[0];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h1C: begin 
                next_ALUout = {Operand1[6:0], Operand1[7]};
                next_C = Operand1[7];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h1D: begin 
                next_ALUout = {Cflag, Operand1[7:1]};
                next_C = Operand1[0];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h1E: begin 
                next_ALUout = {Operand1[6:0], Cflag};
                next_C = Operand1[7];
                next_Z = (next_ALUout == 8'h00);
            end
            8'h27: begin 
                temp16 = Operand1 * Operand2;
                next_ALUout = temp16[7:0];
                next_ALUout2 = temp16[15:8];
                next_Z = (temp16 == 16'b0);
                next_C = (temp16[15:8] != 8'h00);
            end
            default: begin
                next_ALUout = 8'h00;
                next_ALUout2 = 8'h00;
            end
        endcase
    end

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            ALUout <= 8'h00;
            ALUout2 <= 8'h00;
            Zflag <= 1'b0;
            Cflag <= 1'b0;
        end else begin
            if (ALUSave) begin
                ALUout <= next_ALUout;
                ALUout2 <= next_ALUout2;
            end
            if (ZflagSave) begin
                Zflag <= next_Z;
            end
            if (CflagSave) begin
                Cflag <= next_C;
            end
        end
    end

endmodule

//Control Logic

module ControlLogic(
    input Clk,
    input Reset,
    input T1,
    input T2,
    input T3,
    input T4,
    input Zflag,
    input Cflag,
    input [7:0] Opcode,
    output reg PCupdate,
    output reg SRAMRead,
    output reg SRAMWrite,
    output reg StackRead,
    output reg StackWrite,
    output reg ALUSave,
    output reg ZflagSave,
    output reg CflagSave,
    output reg INportRead,
    output reg OUTportWrite,
    output reg RegFileRead,
    output reg RegFileWrite
);

    reg is_alu;
    reg is_load;
    reg is_store;
    reg is_push;
    reg is_pop;
    reg is_in;
    reg is_out;
    reg is_jmp;
    reg is_jz;
    reg is_jc;
    reg invalid_op;

    always @(*) begin
        is_alu = 1'b0;
        is_load = 1'b0;
        is_store = 1'b0;
        is_push = 1'b0;
        is_pop = 1'b0;
        is_in = 1'b0;
        is_out = 1'b0;
        is_jmp = 1'b0;
        is_jz = 1'b0;
        is_jc = 1'b0;
        invalid_op = 1'b0;

        if (Opcode < 8'h30) begin
            is_alu = 1'b1;
        end else begin
            case (Opcode)
                8'h30: is_load = 1'b1;
                8'h31: is_store = 1'b1;
                8'h32: is_push = 1'b1;
                8'h33: is_pop = 1'b1;
                8'h34: is_in = 1'b1;
                8'h35: is_out = 1'b1;
                8'h36: is_jmp = 1'b1;
                8'h37: is_jz = 1'b1;
                8'h38: is_jc = 1'b1;
                default: invalid_op = 1'b1;
            endcase
        end
    end

    always @(*) begin
        PCupdate = 1'b0;
        SRAMRead = 1'b0;
        SRAMWrite = 1'b0;
        StackRead = 1'b0;
        StackWrite = 1'b0;
        ALUSave = 1'b0;
        ZflagSave = 1'b0;
        CflagSave = 1'b0;
        INportRead = 1'b0;
        OUTportWrite = 1'b0;
        RegFileRead = 1'b0;
        RegFileWrite = 1'b0;

        if (Reset || invalid_op) begin
            PCupdate = 1'b0;
            SRAMRead = 1'b0;
            SRAMWrite = 1'b0;
            StackRead = 1'b0;
            StackWrite = 1'b0;
            ALUSave = 1'b0;
            ZflagSave = 1'b0;
            CflagSave = 1'b0;
            INportRead = 1'b0;
            OUTportWrite = 1'b0;
            RegFileRead = 1'b0;
            RegFileWrite = 1'b0;
        end else if (T1) begin
            if (is_alu || is_store || is_push || is_out) begin
                RegFileRead = 1'b1;
            end
        end else if (T2) begin
            if (is_alu) begin
                ALUSave = 1'b1;
                ZflagSave = 1'b1;
                CflagSave = 1'b1;
            end
        end else if (T3) begin
            if (is_load) SRAMRead = 1'b1;
            else if (is_store) SRAMWrite = 1'b1;
            else if (is_push) StackWrite = 1'b1;
            else if (is_pop) StackRead = 1'b1;
            else if (is_in) INportRead = 1'b1;
            else if (is_out) OUTportWrite = 1'b1;
        end else if (T4) begin
            if (is_alu || is_load || is_pop || is_in) begin
                RegFileWrite = 1'b1;
            end else if (is_jmp) begin
                PCupdate = 1'b1;
            end else if (is_jz && Zflag) begin
                PCupdate = 1'b1;
            end else if (is_jc && Cflag) begin
                PCupdate = 1'b1;
            end
        end
    end

endmodule

//Eight Bit Register with Load

module eightbitRegwithLoad(
    input Clk,
    input Reset,
    input load,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'h00;
        end else if (load) begin
            Dataout <= Datain;
        end
    end
endmodule

//Decoder 4-to-16 with Enable

module Decoder4to16_withE(
    input enable,
    input [3:0] sel,
    output reg [15:0] out
);
    always @(*) begin
        if (enable)
            out = 16'b0000000000000001 << sel;
        else
            out = 16'b0;
    end
endmodule

//InPort

module INport(
    input Clk,
    input Reset,
    input INportRead,
    input [7:0] InpExtWorld1,
    input [7:0] InpExtWorld2,
    input [7:0] InpExtWorld3,
    input [7:0] InpExtWorld4,
    input [3:0] Address,
    output reg [7:0] Dataout
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'h00;
        end else if (INportRead) begin
            case(Address)
                4'd0: Dataout <= InpExtWorld1;
                4'd1: Dataout <= InpExtWorld2;
                4'd2: Dataout <= InpExtWorld3;
                4'd3: Dataout <= InpExtWorld4;
                default: Dataout <= 8'h00;
            endcase
        end
    end

endmodule

//OutPort

module OUTport(
    input Clk,
    input Reset,
    input [3:0] Address,
    input [7:0] Datain,
    input OUTportWrite,
    output reg [7:0] OutExtWorld1,
    output reg [7:0] OutExtWorld2,
    output reg [7:0] OutExtWorld3,
    output reg [7:0] OutExtWorld4
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            OutExtWorld1 <= 8'h00;
            OutExtWorld2 <= 8'h00;
            OutExtWorld3 <= 8'h00;
            OutExtWorld4 <= 8'h00;
        end else if (OUTportWrite) begin
            case(Address)
                4'd0: OutExtWorld1 <= Datain;
                4'd1: OutExtWorld2 <= Datain;
                4'd2: OutExtWorld3 <= Datain;
                4'd3: OutExtWorld4 <= Datain;
            endcase
        end
    end

endmodule

//Instant Memory 4096

module InstMEM4096(
    input Clk,
    input Reset,
    input [11:0] Address,
    input InstRead,
    output reg [31:0] Dataout,
    output [7:0] Opcode,
    output [3:0] Destin,
    output [3:0] Source1,
    output [3:0] Source2,
    output [3:0] Source3,
    output [11:0] ADDR,
    output [7:0] ImmData,
    output [3:0] ADDR4
);

    reg [31:0] instmemory [0:4095];

    initial begin
        $readmemb("program.bin", instmemory);
    end

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 32'b0;
        end else if (InstRead) begin
            Dataout <= instmemory[Address];
        end
    end

    assign Opcode = Dataout[31:24];
    assign Destin = Dataout[23:20];
    assign Source1 = Dataout[19:16];
    assign Source2 = Dataout[15:12];
    assign ADDR = Dataout[11:0];
    assign ImmData = Dataout[7:0];
    assign Source3 = Dataout[3:0];
    assign ADDR4 = Dataout[3:0];

endmodule

//MUX 4-to-1 8-Bit

module MUX4to1_8bit(
    input [7:0] in0,
    input [7:0] in1,
    input [7:0] in2,
    input [7:0] in3,
    input [1:0] sel,
    output reg [7:0] out
);
    always @(*) begin
        case(sel)
            2'b00: out = in0;
            2'b01: out = in1;
            2'b10: out = in2;
            2'b11: out = in3;
            default: out = 8'h00;
        endcase
    end
endmodule

//MUX 16-to-1 8-Bit

module MUX16to1_8bit(
    input [7:0] r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15,
    input [3:0] sel,
    output reg [7:0] out
);
    always @(*) begin
        case(sel)
            4'd0: out = r0;
            4'd1: out = r1;
            4'd2: out = r2;
            4'd3: out = r3;
            4'd4: out = r4;
            4'd5: out = r5;
            4'd6: out = r6;
            4'd7: out = r7;
            4'd8: out = r8;
            4'd9: out = r9;
            4'd10: out = r10;
            4'd11: out = r11;
            4'd12: out = r12;
            4'd13: out = r13;
            4'd14: out = r14;
            4'd15: out = r15;
            default: out = 8'h00;
        endcase
    end
endmodule

//Program Counter

module ProgCounter(
    input Clk,
    input Reset,
    input PCenable,
    input PCupdate,
    input [11:0] Address,
    output reg [11:0] PC
);

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            PC <= 12'b0;
        end else if (PCupdate) begin
            PC <= Address;
        end else if (PCenable) begin
            PC <= PC + 1;
        end
    end

endmodule

//Register File

module RegisterFile(
    input Clk,
    input Reset,
    input RegFileRead,
    input RegFileWrite,
    input [7:0] Datain,
    input [3:0] Source1,
    input [3:0] Source2,
    input [3:0] Source3,
    input [3:0] Destin,
    output [7:0] Dataout1,
    output [7:0] Dataout2,
    output [7:0] Dataout3
);
    wire [15:0] write_enables;
    wire [7:0] reg_data [0:15];
    wire [7:0] mux_out1;
    wire [7:0] mux_out2;
    wire [7:0] mux_out3;

    Decoder4to16_withE dest_decoder (
        .enable(RegFileWrite), 
        .sel(Destin), 
        .out(write_enables)
    );

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : reg_array
            eightbitRegwithLoad reg_inst (
                .Clk(Clk),
                .Reset(Reset),
                .load(write_enables[i]),
                .Datain(Datain),
                .Dataout(reg_data[i])
            );
        end
    endgenerate

    MUX16to1_8bit mux1 (
        .r0(reg_data[0]), .r1(reg_data[1]), .r2(reg_data[2]), .r3(reg_data[3]), 
        .r4(reg_data[4]), .r5(reg_data[5]), .r6(reg_data[6]), .r7(reg_data[7]), 
        .r8(reg_data[8]), .r9(reg_data[9]), .r10(reg_data[10]), .r11(reg_data[11]), 
        .r12(reg_data[12]), .r13(reg_data[13]), .r14(reg_data[14]), .r15(reg_data[15]),
        .sel(Source1), 
        .out(mux_out1)
    );

    MUX16to1_8bit mux2 (
        .r0(reg_data[0]), .r1(reg_data[1]), .r2(reg_data[2]), .r3(reg_data[3]), 
        .r4(reg_data[4]), .r5(reg_data[5]), .r6(reg_data[6]), .r7(reg_data[7]), 
        .r8(reg_data[8]), .r9(reg_data[9]), .r10(reg_data[10]), .r11(reg_data[11]), 
        .r12(reg_data[12]), .r13(reg_data[13]), .r14(reg_data[14]), .r15(reg_data[15]),
        .sel(Source2), 
        .out(mux_out2)
    );

    MUX16to1_8bit mux3 (
        .r0(reg_data[0]), .r1(reg_data[1]), .r2(reg_data[2]), .r3(reg_data[3]), 
        .r4(reg_data[4]), .r5(reg_data[5]), .r6(reg_data[6]), .r7(reg_data[7]), 
        .r8(reg_data[8]), .r9(reg_data[9]), .r10(reg_data[10]), .r11(reg_data[11]), 
        .r12(reg_data[12]), .r13(reg_data[13]), .r14(reg_data[14]), .r15(reg_data[15]),
        .sel(Source3), 
        .out(mux_out3)
    );

    eightbitRegwithLoad out_reg1 (
        .Clk(Clk),
        .Reset(Reset),
        .load(RegFileRead),
        .Datain(mux_out1),
        .Dataout(Dataout1)
    );

    eightbitRegwithLoad out_reg2 (
        .Clk(Clk),
        .Reset(Reset),
        .load(RegFileRead),
        .Datain(mux_out2),
        .Dataout(Dataout2)
    );

    eightbitRegwithLoad out_reg3 (
        .Clk(Clk),
        .Reset(Reset),
        .load(RegFileRead),
        .Datain(mux_out3),
        .Dataout(Dataout3)
    );

endmodule

//SRAM 256

module SRAM256(
    input Clk,
    input Reset,
    input [7:0] Address,
    input SRAMRead,
    input SRAMWrite,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    reg [7:0] datamemsmall [0:255];
    integer i;

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'b00000000;
            for (i = 0; i < 256; i = i + 1) begin
                datamemsmall[i] <= 8'b00000000;
            end
        end else begin
            if (SRAMWrite) begin
                datamemsmall[Address] <= Datain;
            end else if (SRAMRead) begin
                Dataout <= datamemsmall[Address];
            end
        end
    end

endmodule

//SRAM 4096

module SRAM4096(
    input Clk,
    input Reset,
    input [11:0] Address,
    input SRAMRead,
    input SRAMWrite,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    reg [7:0] datamemlarge [0:4095];
    integer i;

    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            Dataout <= 8'b00000000;
            for (i = 0; i < 4096; i = i + 1) begin
                datamemlarge[i] <= 8'b00000000;
            end
        end else begin
            if (SRAMWrite) begin
                datamemlarge[Address] <= Datain;
            end else if (SRAMRead) begin
                Dataout <= datamemlarge[Address];
            end
        end
    end

endmodule

//Stack 256

module Stack256(
    input Clk,
    input Reset,
    input StackRead,
    input StackWrite,
    input [7:0] Datain,
    output [7:0] Dataout
);

    wire [7:0] SP_current;
    wire [7:0] SP_next;
    wire [7:0] SRAM_address;
    wire [7:0] sp_plus;
    wire [7:0] sp_minus;
    wire [1:0] safe_op;
    wire sp_load;
    wire safe_sram_write;
    wire safe_sram_read;
    wire [7:0] sram_out;

    StackControlLogic ctrl_logic (
        .StackRead(StackRead),
        .StackWrite(StackWrite),
        .SP(SP_current),
        .safe_op(safe_op),
        .sp_load(sp_load),
        .safe_sram_write(safe_sram_write),
        .safe_sram_read(safe_sram_read),
        .sp_plus(sp_plus),
        .sp_minus(sp_minus)
    );

    MUX4to1_8bit mux_sp_next (
        .in0(SP_current),
        .in1(sp_minus),
        .in2(sp_plus),
        .in3(SP_current),
        .sel(safe_op),
        .out(SP_next)
    );

    MUX4to1_8bit mux_sram_addr (
        .in0(SP_current),
        .in1(sp_minus),
        .in2(SP_current),
        .in3(SP_current),
        .sel(safe_op),
        .out(SRAM_address)
    );

    eightbitRegwithLoad sp_reg (
        .Clk(Clk),
        .Reset(Reset),
        .load(sp_load),
        .Datain(SP_next),
        .Dataout(SP_current)
    );

    SRAM256 stack_memory (
        .Clk(Clk),
        .Reset(Reset),
        .Address(SRAM_address),
        .SRAMRead(safe_sram_read),
        .SRAMWrite(safe_sram_write),
        .Datain(Datain),
        .Dataout(sram_out)
    );

    eightbitRegwithLoad dataout_reg (
        .Clk(Clk),
        .Reset(Reset),
        .load(safe_sram_read),
        .Datain(sram_out),
        .Dataout(Dataout)
    );

endmodule

//Stack Control Logic

module StackControlLogic(
    input StackRead,
    input StackWrite,
    input [7:0] SP,
    output reg [1:0] safe_op,
    output reg sp_load,
    output reg safe_sram_write,
    output reg safe_sram_read,
    output reg [7:0] sp_plus,
    output reg [7:0] sp_minus
);
    always @(*) begin
        if (SP == 8'hFF) begin
            sp_plus = 8'hFF;
        end else begin
            sp_plus = SP + 1;
        end

        if (SP == 8'h00) begin
            sp_minus = 8'h00;
        end else begin
            sp_minus = SP - 1;
        end

        if (StackRead && StackWrite) begin
            safe_op = 2'b00;
            sp_load = 1'b0;
            safe_sram_write = 1'b0;
            safe_sram_read = 1'b0;
        end else if (StackWrite) begin
            if (SP == 8'hFF) begin
                safe_op = 2'b00;
                sp_load = 1'b0;
                safe_sram_write = 1'b0;
                safe_sram_read = 1'b0;
            end else begin
                safe_op = 2'b10;
                sp_load = 1'b1;
                safe_sram_write = 1'b1;
                safe_sram_read = 1'b0;
            end
        end else if (StackRead) begin
            if (SP == 8'h00) begin
                safe_op = 2'b00;
                sp_load = 1'b0;
                safe_sram_write = 1'b0;
                safe_sram_read = 1'b0;
            end else begin
                safe_op = 2'b01;
                sp_load = 1'b1;
                safe_sram_write = 1'b0;
                safe_sram_read = 1'b1;
            end
        end else begin
            safe_op = 2'b00;
            sp_load = 1'b0;
            safe_sram_write = 1'b0;
            safe_sram_read = 1'b0;
        end
    end
endmodule

//Timing Generator

module TimingGen(
    input Clk,
    input Reset,
    output reg T0,
    output reg T1,
    output reg T2,
    output reg T3,
    output reg T4
);


    always @(posedge Clk or posedge Reset) begin
        if (Reset) begin
            T0 <= 1'b1;
            T1 <= 1'b0;
            T2 <= 1'b0;
            T3 <= 1'b0;
            T4 <= 1'b0;
        end else begin
            
            T0 <= T4;
            T1 <= T0;
            T2 <= T1;
            T3 <= T2;
            T4 <= T3;
        end
    end

endmodule