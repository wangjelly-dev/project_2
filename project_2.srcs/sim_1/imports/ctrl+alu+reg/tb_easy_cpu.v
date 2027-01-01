module tb_easy_cpu ();
    reg clk=0;
    reg rst_n=0;
    integer pass_cnt=0;
    integer fail_cnt=0;
    always #10 clk=~clk;
    easy_cpu u_cpu(
        .clk(clk),
        .rst_n(rst_n)
    );
    task waiting;
        input integer n;
        begin
            repeat (n) @(negedge clk);
        end
    endtask
    task check_regs;
        input [4:0] rs_;
        input [31:0] ideal_result;
        begin
            if(u_cpu.u_reg_file.regs[rs_]!==ideal_result)begin
            $display("[ERROR] %0d is %0d,right result is %0d",rs_,u_cpu.u_reg_file.regs[rs_],ideal_result);
            fail_cnt=fail_cnt+1;
            end
            else if(u_cpu.u_reg_file.regs[rs_]===ideal_result)begin
            $display("[PASS] %0d is %0d,right result is %0d",rs_,u_cpu.u_reg_file.regs[rs_],ideal_result);
            pass_cnt=pass_cnt+1;
            end
        end
    endtask
    always @(posedge clk)begin
        $display("time is[%0d],pc is %0h,inst is %0h,we is %0d,alu is %0d",
        $time,u_cpu.pc,u_cpu.inst,u_cpu.reg_write,u_cpu.real_result);
    end
    initial begin
        $display("---SIM BEGIN---");
        #100 rst_n=1;
        waiting(40);
        $display("r1=%0d r2=%0d r3=%0d r4=%0d r5=%0d",
         u_cpu.u_reg_file.regs[1],
         u_cpu.u_reg_file.regs[2],
         u_cpu.u_reg_file.regs[3],
         u_cpu.u_reg_file.regs[4],
         u_cpu.u_reg_file.regs[5]);
        
check_regs(5'd1, 32'd5);
check_regs(5'd2, 32'd3);
check_regs(5'd3, 32'd8);
check_regs(5'd4, 32'd8);
check_regs(5'd5, 32'd13);
check_regs(5'd6, 32'd0);
check_regs(5'd7, 32'd7);
check_regs(5'd8, 32'd0);
check_regs(5'd9, 32'd9);
check_regs(5'd10, 32'd10);
check_regs(5'd11, 32'd11);
        $display("[PASS] is %0d and [ERROR] is %0d",pass_cnt,fail_cnt);
        if(fail_cnt===0)begin
            $display("[PASS]it's ok");
        end else begin
            $display("[ERROR]some is fail");
        end
        $display("---SIM END---");
        $finish;
    end
endmodule
