`timescale 1ns/1ps
module real_note_tb;
    reg clk = 0;
    reg rst = 1;
    reg signed [15:0] sample = 0;
    wire [15:0] period;
    wire valid;
    integer n;

    reg[15:0] audio [0:47999];

    period_counter dut(
        .clk(clk), .rst(rst), .sample(sample), .period(period), .valid(valid)
    );

    always #5 clk = ~clk;

    initial begin
        $readmemh("sim/A_bowed_intune.mem", audio);
        repeat (2) @(posedge clk);
        rst <= 0;
        for (n=0; n<4800; n=n+1) begin
            sample <= audio[n];
            @(posedge clk);
            if (valid) $display("period = %0d", period);
        end
        $finish;
    end
endmodule