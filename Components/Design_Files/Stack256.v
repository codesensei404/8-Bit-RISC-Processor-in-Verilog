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