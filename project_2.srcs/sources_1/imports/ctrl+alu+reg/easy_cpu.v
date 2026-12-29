module easy_cpu (
    input wire clk,
    input wire rst_n
);
    wire reg_write,mem_to_reg,mem_read,mem_write;
    wire reg_dst,branch,jump,alu_src;
    wire [4:0] shamt,rs,rt,rd,write_addr;
    wire [3:0] alu_op;
    wire [31:0] alu_1;
    wire [31:0] alu_2;
    wire [31:0] alu_2_;
    wire [31:0] imm;
    wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] rdata1;
    wire [31:0] rdata2;
    wire [31:0] real_result;
    wire [31:0] inst;
    wire [31:0] mem_rdata;
    wire [31:0]write_back_data;
    pc_reg u_pc(
        .clk(clk),
        .rst_n(rst_n),
        .pc(pc),
        .next_pc(next_pc),
        .en(1'b1)
    );
    inst_rom u_inst_rom(
        .addr(pc[11:2]),
        .inst(inst)
    );
    assign rs=inst[25:21];
    assign rt=inst[20:16];
    assign rd=inst[15:11];
    assign shamt=inst[10:6];
    assign write_addr=(reg_dst)?rd:rt;
   assign next_pc = pc + 32'd4 +
                 ((branch && (alu_1 != alu_2_)) ? imm : 32'd0);
    ctrl u_ctrl(
        .inst(inst),
        .alu_op(alu_op),
        .reg_write(reg_write),
        .mem_to_reg(mem_to_reg),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .branch(branch),
        .jump(jump),
        .alu_src(alu_src),
        .reg_dst(reg_dst)
    );
    imm_execute u_imm_execute(
        .inst(inst),
        .imm(imm)
    );
    reg_file u_reg_file(
        .clk(clk),
        .rst_n(rst_n),
        .we(reg_write),
        .rs(rs),
        .rt(rt),
        .rd(write_addr),
        .write_data(write_back_data),
        .real_data1(alu_1),
        .real_data2(alu_2_)
    );
    assign alu_2=(alu_src)?imm:alu_2_;
    alu u_alu(
        .alu_op(alu_op),
        .alu_a(alu_1),
        .alu_b(alu_2),
        .shamt(shamt),
        .alu_result(real_result)
    );
        data_mem u_data_mem(
        .clk(clk),
        .we(mem_write),
        .re(mem_read),
        .addr(real_result),
        .wdata(alu_2_),
        .rdata(mem_rdata)
    );

    assign write_back_data = mem_to_reg ? mem_rdata : real_result;

    
endmodule