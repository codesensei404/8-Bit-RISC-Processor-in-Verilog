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