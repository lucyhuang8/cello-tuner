module tuner_top (
    input wire clk,
    input wire rst,
    input wire sample_valid,
    input wire signed [15:0] sample,
    output wire [9:0] period,
    output wire [1:0] note, //0=C, 1=G, 2=D, 3=a
    output wire [9:0] target,
    output wire [9:0] total,
    output wire flat,
    output wire sharp,
    output wire done
);

    reg signed [15:0] audio [0:2047];
    reg [10:0] count;
    reg full;
    reg start;

    wire [9:0] i;
    wire [9:0] slide;
    wire [10:0] later = i + slide;

    autocorrelation detector (
        .clk(clk), .rst(rst), .start(start), .a(audio[i]), .b(audio[later]), .i(i), .slide(slide), .period(period), .total(total), .done(done)
    );

    note_detector namer (
        .period(period), .total(total), .note(note), .target(target), .flat(flat), .sharp(sharp)
    );

    always @(posedge clk) begin
        start <= 0;
        if (rst) begin
            count <= 0;
            full <= 0;
        end else if (!full) begin
            if (sample_valid) begin
                audio[count] <= sample;
                if (count == 1799) begin
                    count <= 0;
                    full <= 1;
                    start <= 1;
                end else begin
                    count <= count + 1;
                end
            end
        end else if (done) begin
            full <= 0;
        end
    end
endmodule