`timescale 1ns/1ps
module tuner_top_tb;
    reg clk = 0;
    reg rst = 1;
    reg sample_valid = 0;
    reg signed [15:0] sample = 0;
    wire [9:0] period;
    wire [1:0] note;
    wire [9:0] target;
    wire [9:0] total;
    wire flat, sharp, done;
    integer n;

    reg signed [15:0] audio [0:47999];

    tuner_top dut (
        .clk(clk), .rst(rst), .sample_valid(sample_valid), .sample(sample), .period(period), .note(note), .target(target), .total(total), .flat(flat), .sharp(sharp), .done(done)
    );

    always #5 clk = ~clk;

    task test_clip(input[8*40-1:0] file);
        begin
            $readmemh(file, audio);
            sample_valid = 1;
            for (n=0; n<1900; n=n+1) begin
                sample = audio[n];
                @(negedge clk);
            end
            sample_valid = 0;
            while (!done) @(negedge clk);
            $display("%0s: period %0d, total %0d, note %0d, flat %b, sharp %b", file, period, total, note, flat, sharp);
        end
    endtask

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        test_clip("sim/C_bowed_flat-15.mem");
        test_clip("sim/C_bowed_intune.mem");
        test_clip("sim/C_bowed_sharp+15.mem");
        test_clip("sim/G_bowed_flat-15.mem");
        test_clip("sim/G_bowed_intune.mem");
        test_clip("sim/G_bowed_sharp+15.mem");
        test_clip("sim/D_bowed_flat-15.mem");
        test_clip("sim/D_bowed_intune.mem");
        test_clip("sim/D_bowed_sharp+15.mem");
        test_clip("sim/A_bowed_flat-15.mem");
        test_clip("sim/A_bowed_intune.mem");
        test_clip("sim/A_bowed_sharp+15.mem");
        $finish;
    end
endmodule