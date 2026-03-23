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