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
