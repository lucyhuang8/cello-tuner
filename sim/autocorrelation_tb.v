`timescale 1ns/1ps
module autocorrelation_tb;
    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    wire [9:0] i;
    wire [9:0] slide;
    wire [9:0] period;
    wire [9:0] total;
    wire done;
    wire [10:0] later = i + slide;

    reg signed [15:0] audio [0:47999];

    autocorrelation dut (
        .clk(clk), .rst(rst), .start(start), .a(audio[i]), .b(audio[later]), .i(i), .slide(slide), .period(period), .done(done), .total(total)
    );

    always #5 clk = ~clk;

    task test_clip(input [8*40-1:0] file);
        begin
            $readmemh(file, audio);
            start = 1;
            @(negedge clk);
            start = 0;
            while (!done) @(negedge clk);
            $display("%0s: period %0d, pitch %0.1f Hz, total %0d", file, period, 48000.0 / period, total);
            // $display("%0s: period %0d, total %0d", file, period, total)
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        test_clip("sim/C_bowed_intune.mem");
        test_clip("sim/G_bowed_intune.mem");
        test_clip("sim/D_bowed_intune.mem");
        test_clip("sim/A_bowed_intune.mem");
        $finish;
    end
endmodule