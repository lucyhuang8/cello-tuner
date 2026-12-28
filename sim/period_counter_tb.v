`timescale 1ns/1ps
module period_counter_tb;
    localparam real RATE = 48000;
    localparam real FREQ = 220;

    reg clk = 0;
    reg rst = 1;
    reg signed [15:0] sample = 0;
    wire [15:0] period;
    wire valid;
    integer n;

    period_counter dut (
        .clk(clk), .rst(rst), .sample(sample), .period(period), .valid(valid)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        for (n=0; n<2000; n=n+1) begin
            sample = $rtoi(10000.0 * $sin(2.0 * 3.14159265 * FREQ * n/RATE));
            @(negedge clk);
            if (valid) $display("period = %0d", period);
        end
        $finish;
    end
endmodule