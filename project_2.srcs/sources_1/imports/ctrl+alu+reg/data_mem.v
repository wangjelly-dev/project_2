module data_mem(
    input  wire        clk,
    input  wire        we,
    input  wire        re,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:1023];

    assign rdata = re ? mem[addr[11:2]] : 32'd0;

    always @(posedge clk) begin
        if (we)
            mem[addr[11:2]] <= wdata;
    end
endmodule