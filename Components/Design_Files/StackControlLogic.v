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