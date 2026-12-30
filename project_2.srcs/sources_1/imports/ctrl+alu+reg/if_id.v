module if_id(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        flush,
    input  wire        stall,
    input  wire [31:0] inst_in,
    input  wire [31:0] pc4_in,
    output reg  [31:0] inst_out,
    output reg  [31:0] pc4_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            inst_out <= 32'd0;
            pc4_out  <= 32'd0;
        end
        else if (flush) begin
            inst_out <= 32'd0;
            pc4_out  <= 32'd0;
        end
        else if (!stall) begin
            inst_out <= inst_in;
            pc4_out  <= pc4_in;
        end
    end
endmodule
