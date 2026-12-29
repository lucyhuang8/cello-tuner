`timescale 1ns/1ps
module note_detector_tb;
    reg [9:0] period;
    reg [9:0] total;
    wire [1:0] note;
    wire [9:0] target;
    wire flat;
    wire sharp;

    note_detector dut (
        .period(period), .total(total), .note(note), .target(target), .flat(flat), .sharp(sharp)
    );

    task test_period(input [9:0] p, input [9:0] t);
        begin
            period = p;
            total = t;
            #1;
            $display("period %0d: note %0d, target %0d, flat %b, sharp %b", period, note, target, flat, sharp);
        end
    endtask

    initial begin
        test_period(733, 733); // C, in tune
        // test_period(490);
        test_period(329, 657); // D, flat
        test_period(219, 656); // A, in tune
        test_period(216, 649); // A, sharp
        $finish;
    end
endmodule