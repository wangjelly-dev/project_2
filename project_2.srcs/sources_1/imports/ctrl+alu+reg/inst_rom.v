module inst_rom(          //指令存储器，定义inst_rom模块，之后在顶层easy_cpu.v例化�?
    input wire [9:0] addr,
    output wire [31:0] inst
);
    reg [31:0] inst_reg [0:1023];
    initial begin
        $readmemh("C:/Users/JELLY/Documents/deepseek-harness/default-workspace/vivado-debug/inst_clean.txt", inst_reg);
    end
    assign inst=inst_reg[addr];
endmodule