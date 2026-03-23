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