module reg_file(
    input wire clk,
    input wire rst_n,
    input wire [4:0] rs,
    input wire [4:0] rt,
    input wire [4:0] rd,
    input wire we, 
    input wire [31:0] write_data,
    output wire [31:0] real_data1,
    output wire [31:0] real_data2
);
    integer i;
    reg [31:0] regs [0:31];
    assign real_data1=(rs==5'd0)?32'd0:regs[rs];
    assign real_data2=(rt==5'd0)?32'd0:regs[rt];
    always@(posedge clk or negedge rst_n)begin
        if(!rst_n)begin
            for(i=0;i<32;i=i+1)begin
                regs[i]<=32'd0;                
            end
        end
        else if(we&&rd!=5'd0)begin
            regs[rd]<=write_data;
        end
    end
endmodule