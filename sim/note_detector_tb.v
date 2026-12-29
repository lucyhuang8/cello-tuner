`timescale 1ns/1ps
module note_detector_tb;
    reg [9:0] period;
    wire [1:0] note;
    wire [9:0] target;
    wire flat;
    wire sharp;

    note_detector dut (
        .period(period), .note(note), .target(target), .flat(flat), .sharp(sharp)
    );

    task test_period(input [9:0] p);
        begin
            period = p;
            #1;
            $display("period %0d: note %0d, target %0d, flat %b, sharp %b", period, note, target, flat, sharp);
        end
    endtask

    initial begin
        test_period(733);
        test_period(490);
        test_period(329);
        test_period(219);
        test_period(216);
        $finish;
    end
endmodule