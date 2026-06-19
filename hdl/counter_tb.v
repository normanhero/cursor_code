`timescale 1ns/1ps

module counter_tb;

    parameter WIDTH = 8;

    reg              clk;
    reg              rst_n;
    reg              en;
    wire [WIDTH-1:0] count;

    // 实例化被测模块
    counter #(.WIDTH(WIDTH)) uut (
        .clk   (clk),
        .rst_n (rst_n),
        .en    (en),
        .count (count)
    );

    // 时钟：10ns 周期
    initial clk = 0;
    always #5 clk = ~clk;

    // 任务：等待 N 个时钟上升沿
    task wait_cycles;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1)
                @(posedge clk);
        end
    endtask

    // 检查宏
    `define CHECK(desc, got, exp) \
        if ((got) !== (exp)) \
            $display("FAIL [%0t] %s: got=%0d exp=%0d", $time, desc, got, exp); \
        else \
            $display("PASS [%0t] %s", $time, desc);

    integer i;

    initial begin
        // 初始化
        rst_n = 0;
        en    = 0;

        // --- 测试 1：异步复位 ---
        #3;  // 复位在时钟沿之间生效（验证异步性）
        `CHECK("async reset", count, 0)

        // --- 测试 2：复位释放后，使能禁止时不计数 ---
        @(negedge clk);
        rst_n = 1;
        en    = 0;
        wait_cycles(4);
        `CHECK("en=0 no count", count, 0)

        // --- 测试 3：正常计数 ---
        en = 1;
        for (i = 1; i <= 10; i = i + 1) begin
            wait_cycles(1);
            `CHECK("counting", count, i)
        end

        // --- 测试 4：暂停计数 ---
        en = 0;
        wait_cycles(4);
        `CHECK("pause count", count, 10)

        // --- 测试 5：继续计数 ---
        en = 1;
        wait_cycles(3);
        `CHECK("resume count", count, 13)

        // --- 测试 6：计数器溢出回零 ---
        // 先快速计到 255
        wait_cycles(255 - 13);
        `CHECK("reach max", count, {WIDTH{1'b1}})
        wait_cycles(1);
        `CHECK("overflow wrap", count, 0)

        // --- 测试 7：运行时异步复位 ---
        wait_cycles(5);
        rst_n = 0;
        #2;  // 不在时钟沿，验证异步
        `CHECK("async rst mid-run", count, 0)
        @(negedge clk);
        rst_n = 1;

        $display("\n=== All tests done ===");
        $finish;
    end

    // 波形记录（可选，需仿真器支持）
    initial begin
        $dumpfile("counter_tb.vcd");
        $dumpvars(0, counter_tb);
    end

endmodule
