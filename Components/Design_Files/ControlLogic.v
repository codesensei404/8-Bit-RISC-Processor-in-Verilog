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