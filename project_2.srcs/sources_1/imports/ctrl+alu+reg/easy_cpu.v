module easy_cpu (
    input wire clk,
    input wire rst_n
);
    // ---------------- IF ----------------
    wire [31:0] pc;//线，连接端口，来传输信号。
    wire [31:0] pc_plus4;
    wire [31:0] if_instr;
    wire [31:0] inst;

    assign pc_plus4 = pc + 32'd4;//持续的赋值

    wire load_use;//下一拍load_use=0,被保持的信号指令才进入ID/EX，LW的结果MEM/WB，
                  //可以通过MEM/WB-》EX前递
    wire id_ex_branch;
    wire branch_taken;
    wire [31:0] branch_target;
    
    pc_reg u_pc(//例化
        .clk(clk),//输入或者输出端口（线）,位宽需要匹配。
        .rst_n(rst_n),
        .en(~load_use),
        .next_pc(branch_taken ? branch_target : pc_plus4),
        .pc(pc)
    );

    inst_rom u_inst_rom(
        .addr(pc[11:2]),
        .inst(if_instr)
    );
    assign inst = if_instr;

    wire [31:0] if_id_inst;
    wire [31:0] if_id_pc4;
    if_id u_if_id(
        .clk(clk),
        .rst_n(rst_n),
        .flush(branch_taken),//无冒险，不停顿不冲刷//BNE跳转则清空IF/ID和ID/EX寄存器的两条错误指令（完整两级冲刷）
        .stall(load_use),
        .inst_in(if_instr),
        .pc4_in(pc_plus4),//把当前IF指令的pc+4送进去（后一条指令）
        .inst_out(if_id_inst),
        .pc4_out(if_id_pc4)//取出已经存好的pc+4（前一条指令）
    );

    // ---------------- ID ----------------
    wire [4:0] id_rs;
    wire [4:0] id_rt;
    wire [4:0] id_rd;
    assign id_rs = if_id_inst[25:21];
    assign id_rt = if_id_inst[20:16];
    assign id_rd = if_id_inst[15:11];

    wire [3:0] id_alu_op;
    wire id_reg_write;//在ID级产生控制信号如下
    wire id_reg_dst;
    wire id_alu_src;
    wire id_mem_to_reg;
    wire id_mem_read;
    wire id_mem_write;
    wire id_branch;
    wire id_jump;

    ctrl u_ctrl(
        .inst(if_id_inst),
        .alu_op(id_alu_op),
        .reg_write(id_reg_write),
        .alu_src(id_alu_src),
        .branch(id_branch),
        .mem_to_reg(id_mem_to_reg),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .reg_dst(id_reg_dst),
        .jump(id_jump)
    );

    wire [31:0] id_imm;
    imm_execute u_imm_execute(//立即数扩展：把一个32位指令送入imm_execute,根据指令类型输出扩展后的32位立即数
        .inst(if_id_inst),
        .imm(id_imm)
    );

    wire [4:0] id_dest;
    assign id_dest = id_reg_dst ? id_rd : id_rt;

    wire [31:0] id_rdata1;
    wire [31:0] id_rdata2;
    wire [31:0] write_back_data;
    wire [4:0]  mem_wb_dest;
    wire        mem_wb_reg_write;

    reg_file u_reg_file(
        .clk(clk),
        .rst_n(rst_n),
        .rs(id_rs),
        .rt(id_rt),
        .rd(mem_wb_dest),
        .we(mem_wb_reg_write),
        .write_data(write_back_data),
        .real_data1(id_rdata1),
        .real_data2(id_rdata2)
    );

    //WB->ID bypass
    wire [31:0]id_rs_val;
    wire [31:0]id_rt_val;

    assign id_rs_val=(mem_wb_reg_write &&(mem_wb_dest!=5'd0)
    &&(mem_wb_dest==id_rs))?write_back_data:id_rdata1;

    assign id_rt_val=(mem_wb_reg_write&&(mem_wb_dest!=5'd0)
    &&(mem_wb_dest==id_rt))?write_back_data:id_rdata2;

    // ---------------- ID/EX ----------------
    wire [31:0] id_ex_pc4;
    wire [31:0] id_ex_rs_val;
    wire [31:0] id_ex_rt_val;
    wire [31:0] id_ex_imm;
    wire [4:0]  id_ex_rs;
    wire [4:0]  id_ex_rt;
    wire [4:0]  id_ex_dest;
    wire        id_ex_reg_write;
    wire        id_ex_mem_to_reg;
    wire        id_ex_mem_read;
    wire        id_ex_mem_write;
    wire        id_ex_alu_src;
    wire [3:0]  id_ex_alu_op;
   

    id_ex u_id_ex(
        .clk(clk),
        .rst_n(rst_n),
        .clear(load_use||branch_taken),//停顿那一拍：pc不变，IF/ID保持当前指令，ID/EX清空，下一拍进EX的是气泡
        .pc4_in(if_id_pc4),            //BNE跳转ID/EX清成气泡，丢弃ID已经译码的指令
        .rs_val_in(id_rs_val),
        .rt_val_in(id_rt_val),
        .imm_in(id_imm),
        .rs_in(id_rs),
        .rt_in(id_rt),
        .dest_in(id_dest),
        .reg_write_in(id_reg_write),
        .mem_to_reg_in(id_mem_to_reg),
        .mem_read_in(id_mem_read),
        .mem_write_in(id_mem_write),
        .alu_src_in(id_alu_src),
        .alu_op_in(id_alu_op),
        .pc4_out(id_ex_pc4),
        .rs_val_out(id_ex_rs_val),
        .rt_val_out(id_ex_rt_val),
        .imm_out(id_ex_imm),
        .rs_out(id_ex_rs),
        .rt_out(id_ex_rt),
        .dest_out(id_ex_dest),
        .reg_write_out(id_ex_reg_write),
        .mem_to_reg_out(id_ex_mem_to_reg),
        .mem_read_out(id_ex_mem_read),
        .mem_write_out(id_ex_mem_write),
        .alu_src_out(id_ex_alu_src),
        .alu_op_out(id_ex_alu_op),
        .branch_in(id_branch),
        .branch_out(id_ex_branch)
    );
    //数据冒险
    assign load_use = id_ex_mem_read && (id_ex_dest != 5'd0)
    &&((id_ex_dest ==id_rs)||(id_ex_dest==id_rt)); 
    //现在 EX 级是 LW，而且 LW 要写的寄存器，正好是现在 ID 级指令要读的 rs 或 rt
//数据还没从内存出来，后面的指令不能马上进 EX
//load_use=1，停一拍

    // ---------------- EX ----------------
    wire [31:0] ex_alu_b;
    wire [31:0] real_result;
    wire  exm_a_hit,exm_b_hit;//声明前递信号
    wire  mwb_a_hit,mwb_b_hit;
    wire [31:0] ex_rs_val;
    wire [31:0] ex_rt_val;

    assign ex_alu_b = id_ex_alu_src ? id_ex_imm : ex_rt_val;
    alu u_alu(
        .alu_op(id_ex_alu_op),
        .alu_a(ex_rs_val),
        .alu_b(ex_alu_b),
        .shamt(5'b00000),
        .alu_result(real_result)
    );

   
    assign branch_target = id_ex_pc4 + id_ex_imm;
    assign branch_taken = id_ex_branch && (ex_rs_val != ex_rt_val);

    // ---------------- EX/MEM ----------------
    wire [31:0] ex_mem_alu_result;
    wire [31:0] ex_mem_wdata;
    wire [4:0]  ex_mem_dest;
    wire        ex_mem_reg_write;
    wire        ex_mem_mem_to_reg;
    wire        ex_mem_mem_read;
    wire        ex_mem_mem_write;

    ex_mem u_ex_mem(
        .clk(clk),
        .rst_n(rst_n),
        .alu_result_in(real_result),
        .wdata_in(ex_rt_val),
        .dest_in(id_ex_dest),
        .reg_write_in(id_ex_reg_write),
        .mem_to_reg_in(id_ex_mem_to_reg),
        .mem_read_in(id_ex_mem_read),
        .mem_write_in(id_ex_mem_write),
        .alu_result_out(ex_mem_alu_result),
        .wdata_out(ex_mem_wdata),
        .dest_out(ex_mem_dest),
        .reg_write_out(ex_mem_reg_write),
        .mem_to_reg_out(ex_mem_mem_to_reg),
        .mem_read_out(ex_mem_mem_read),
        .mem_write_out(ex_mem_mem_write)
    );

    assign exm_a_hit = ex_mem_reg_write && (ex_mem_dest != 5'd0)
                     && (ex_mem_dest == id_ex_rs);
                     //dest是上一条指令的写地址
                     //rs/rt是当前指令的读地址
    ////比较两个地址编号相等-》数据冒险-》前递
    assign exm_b_hit = ex_mem_reg_write && (ex_mem_dest != 5'd0)
                     && (ex_mem_dest == id_ex_rt);
    assign mwb_a_hit = mem_wb_reg_write && (mem_wb_dest != 5'd0)
                     && (mem_wb_dest == id_ex_rs);
    assign mwb_b_hit = mem_wb_reg_write && (mem_wb_dest != 5'd0)
                     && (mem_wb_dest == id_ex_rt);

    assign ex_rs_val = exm_a_hit ? ex_mem_alu_result :
                       mwb_a_hit ? write_back_data : id_ex_rs_val;

    assign ex_rt_val = exm_b_hit ? ex_mem_alu_result :
                       mwb_b_hit ? write_back_data : id_ex_rt_val;

    // ---------------- MEM ----------------
    wire [31:0] mem_rdata;
    data_mem u_data_mem(
        .clk(clk),
        .we(ex_mem_mem_write),
        .re(ex_mem_mem_read),
        .addr(ex_mem_alu_result),
        .wdata(ex_mem_wdata),
        .rdata(mem_rdata)
    );

    // ---------------- MEM/WB ----------------
    mem_wb u_mem_wb(
        .clk(clk),
        .rst_n(rst_n),
        .alu_result_in(ex_mem_alu_result),
        .mem_rdata_in(mem_rdata),
        .mem_to_reg_in(ex_mem_mem_to_reg),
        .reg_write_in(ex_mem_reg_write),
        .dest_in(ex_mem_dest),
        .write_data_out(write_back_data),
        .reg_write_out(mem_wb_reg_write),
        .dest_out(mem_wb_dest)
    );

    // compatibility names for the existing debug display
    wire reg_write;
    assign reg_write = mem_wb_reg_write;


endmodule
