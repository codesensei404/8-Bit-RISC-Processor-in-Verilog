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