module eightbitRegwithload(
    input clk,
    input reset,
    input load,
    input [7:0] Datain,
    output reg [7:0] Dataout
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            Dataout <= 8'h00;
        end else if (load) begin
            Dataout <= Datain;
        end
    end
endmodule