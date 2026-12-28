`timescale 1ns/1ps
module slide_score_tb;
    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [9:0] slide = 0;
    wire [9:0] i;
    wire [25:0] score;
    wire done;
    wire [10:0] later = i+slide;
    reg signed [15:0] audio [0:47999];
    slide_score dut (
        .clk(clk), .rst(rst), .start(start), .a(audio[i]), .b(audio[later]), .i(i), .score(score), .done(done)
    );

    always #5 clk = ~clk;

    task test_slide(input [9:0] s);
        begin
            slide = s;
            start = 1;
            @(negedge clk);
            start = 0;
            while (!done) @(negedge clk);
            $display("slide %0d: score %0d", slide, score);
        end
    endtask

    initial begin
        $readmemh("sim/A_bowed_intune.mem", audio);
        repeat (2) @(negedge clk);
        rst = 0;
        test_slide(100);
        test_slide(150);
        test_slide(218);
        test_slide(300);
        test_slide(436);
        test_slide(654);
        $finish;
    end
endmodule