module id_ex(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clear,
    input  wire [31:0] pc4_in,
    input  wire [31:0] rs_val_in,
    input  wire [31:0] rt_val_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rs_in,
    input  wire [4:0]  rt_in,
    input  wire [4:0]  dest_in,
    input  wire        reg_write_in,
    input  wire        mem_to_reg_in,
    input  wire        mem_read_in,
    input  wire        mem_write_in,
    input  wire        alu_src_in,
    input  wire [3:0]  alu_op_in,
    input  wire        branch_in,
    output reg  [31:0] pc4_out,
    output reg  [31:0] rs_val_out,
    output reg  [31:0] rt_val_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rs_out,
    output reg  [4:0]  rt_out,
    output reg  [4:0]  dest_out,
    output reg         reg_write_out,
    output reg         mem_to_reg_out,
    output reg         mem_read_out,
    output reg         mem_write_out,
    output reg         alu_src_out,
    output reg  [3:0]  alu_op_out,
    output reg         branch_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc4_out        <= 32'd0;
            rs_val_out     <= 32'd0;
            rt_val_out     <= 32'd0;
            imm_out        <= 32'd0;
            rs_out         <= 5'd0;
            rt_out         <= 5'd0;
            dest_out       <= 5'd0;
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            alu_src_out    <= 1'b0;
            alu_op_out     <= 4'b0000;
            branch_out     <= 1'b0;
        end
        else if (clear) begin
            pc4_out        <= 32'd0;
            rs_val_out     <= 32'd0;
            rt_val_out     <= 32'd0;
            imm_out        <= 32'd0;
            rs_out         <= 5'd0;
            rt_out         <= 5'd0;
            dest_out       <= 5'd0;
            reg_write_out  <= 1'b0;
            mem_to_reg_out <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            alu_src_out    <= 1'b0;
            alu_op_out     <= 4'b0000;
            branch_out     <= 1'b0;
        end
        else begin
            pc4_out        <= pc4_in;
            rs_val_out     <= rs_val_in;
            rt_val_out     <= rt_val_in;
            imm_out        <= imm_in;
            rs_out         <= rs_in;
            rt_out         <= rt_in;
            dest_out       <= dest_in;
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            alu_src_out    <= alu_src_in;
            alu_op_out     <= alu_op_in;
            branch_out     <= branch_in;
        end
    end
endmodule
