module mem_wb(
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] alu_result_in,
    input  wire [31:0] mem_rdata_in,
    input  wire        mem_to_reg_in,
    input  wire        reg_write_in,
    input  wire [4:0]  dest_in,
    output reg  [31:0] write_data_out,
    output reg         reg_write_out,
    output reg  [4:0]  dest_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_data_out <= 32'd0;
            reg_write_out  <= 1'b0;
            dest_out       <= 5'd0;
        end
        else begin
            write_data_out <= mem_to_reg_in ? mem_rdata_in : alu_result_in;
            reg_write_out  <= reg_write_in;
            dest_out       <= dest_in;
        end
    end
endmodule
