`timescale 1ns/1ps
module tb_cnt4;
    reg        clk   = 1'b0;
    reg        rst_n = 1'b0;
    reg        en    = 1'b1;
    wire [3:0] q;

    cnt4 dut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .q     (q)
    );

    always #10 clk = ~clk; // 50 MHz test clock

    initial begin
        $dumpfile("build/cnt4.vcd");
        $dumpvars(0, tb_cnt4);

        #25 rst_n = 1'b1;
        repeat (10) @(posedge clk);
        #1;
        if (q !== 4'd10) begin
            $display("[FAIL] Expected q=10, got q=%0d", q);
            $fatal(1);
        end
        en = 1'b0;
        repeat (4) @(posedge clk);
        #1;
        if (q !== 4'd10) begin
            $display("[FAIL] Expected hold q=10, got q=%0d", q);
            $fatal(1);
        end
        $display("[PASS] tb_cnt4 passed (q=%0d, VCD written to build/cnt4.vcd)", q);
        $finish;
    end
endmodule
