module autocorrelation (
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [15:0] a, // audio[i]
    input wire signed [15:0] b, // audio[i+slide]
    output wire [9:0] i,
    output reg [9:0] slide,
    output reg [9:0] period, // answer
    output reg done,
    output reg [9:0] total
);

    localparam IDLE = 0, SCORE = 1, WALK = 2, DOWNHILL = 3;
    reg [1:0] state;

    reg go;
    wire [25:0] score;
    wire score_done;

    reg [25:0] scores [0:1023];
    reg [25:0] worst;
    wire [25:0] limit = worst / 4;

    reg second;
    wire [1:0] cycles = (slide > 400) ? 1 : // G and C, period 490 and 734 respectively, fit only 1 time into 800 (slide max)
                        (slide > 267) ? 2 : // D, period 327 fits 2 times into 800 (slide max)
                                        3; // A, period 218 fits 3 times into 800 (slide max)

    slide_score scorer (
        .clk(clk), .rst(rst), .start(go), .a(a), .b(b), .i(i), .score(score), .done(score_done)
    );

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            go <=0;
            slide <= 150;
            period <= 0;
            worst <= 0;
            done <= 0;
            second <= 0;
            total <= 0;
        end else begin
            go <= 0;
            done <= 0;
            case (state)
                IDLE: if (start) begin
                    slide <= 150;
                    worst <= 0;
                    second <= 0;
                    go <= 1;
                    state <= SCORE;
                end

                SCORE: if (score_done) begin
                    scores[slide] <= score;
                    if (score > worst) worst <= score;

                    if (slide == 800) begin
                        slide <= 150;
                        state <= WALK;
                    end else begin
                        slide <= slide + 1;
                        go <= 1;
                    end
                end

                WALK: begin
                    if (slide == 800 || scores[slide] < limit)
                        state <= DOWNHILL;
                    else 
                        slide <= slide + 1;
                end

                DOWNHILL: begin
                    if (slide < 800 && scores[slide + 1] < scores[slide])
                        slide <= slide + 1;
                    else if (!second) begin
                        period <= slide;
                        slide <= slide * cycles - 4;
                        second <= 1;
                    end else begin
                        total <= slide;
                        done <= 1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule