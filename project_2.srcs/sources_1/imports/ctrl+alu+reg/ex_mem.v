module ex_mem(
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] wdata_in,
    input  wire [4:0]  dest_in,
    input  wire        reg_write_in,
    input  wire        mem_to_reg_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    output reg  [31:0] alu_result_out,
    output reg  [31:0] wdata_out,
    output reg  [4:0]  dest_out,
    output reg         reg_write_out,
    output reg         mem_to_reg_out,
    output reg         mem_read_out,
    output reg         mem_write_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alu_result_out <= 32'd0;
            wdata_out      <= 32'd0;
            dest_out       <= 5'd0;
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
        end
        else begin
            alu_result_out <= alu_result_in;
            wdata_out      <= wdata_in;
            dest_out       <= dest_in;
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
        end
    end
endmodule
