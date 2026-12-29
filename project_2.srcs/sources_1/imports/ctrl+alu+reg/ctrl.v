module ctrl(
    input wire [31:0] inst,
    output reg [3:0] alu_op,
    output reg reg_write,
    output reg alu_src,
    output reg branch,
    output reg mem_to_reg,
    output reg mem_read,
    output reg mem_write,
    output reg reg_dst,
    output reg jump
);
    wire [5:0] opcode=inst[31:26];
    wire [5:0] funct=inst[5:0];
    always@(*)begin
        reg_dst=1;
        reg_write=0;
        alu_src=0;
        mem_to_reg=0;
        mem_read=0;
        mem_write=0;
        branch=0;
        jump=0;
        alu_op=4'b0000;
    case(opcode)
        6'b000000:begin
        reg_write=1;  
        reg_dst=1;  
        alu_src=0;
        case(funct)
            6'b100000:alu_op=4'b0000;   //add
            6'b100001:alu_op=4'b0000;   //ADDU
            /*6'b100010:alu_op=4'b0001;   //sub
            6'b100100:alu_op=4'b0010;   //and
            6'b100101:alu_op=4'b0011;   //or
            6'b100110:alu_op=4'b0100;   // xor
            6'b101010:alu_op=4'b0101;   // slt
            6'b000000:alu_op=4'b0110;   // sll
            6'b000010:alu_op=4'b0111;   // srl
        */endcase
        end
        6'b001000:begin                     //addi
           alu_src=1;  
           reg_write=1;  
           reg_dst=0;  
           alu_op=4'b0000;
        end

        6'b001101:begin   //ORI = OR Immediate
            alu_src=1;
            reg_write=1;
            reg_dst=0;
            alu_op=4'b0011;
        end
        6'b100011:begin                     //lw
           reg_write=1;
           reg_dst=0;
           mem_to_reg=1;
           mem_read=1;
           alu_src=1;
           alu_op=4'b0000;
        end
        6'b101011:begin                     //sw
           mem_write=1;
           alu_src=1;
           alu_op=4'b0000;
        end
        //6'b000100:begin                     //beq
          // branch=1;
        //end
        6'b000101:begin                    // bne
            branch=1;
        end/*
        6'b000010:begin                    // j
            jump=1;
        end*/
    endcase
    end
endmodule