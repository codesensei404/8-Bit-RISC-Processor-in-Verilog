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