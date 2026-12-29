module autocorrelation (
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [15:0] a, // audio[i]
    input wire signed [15:0] b, // audio[i+slide]
    output wire [9:0] i,
    output reg [9:0] slide,
    output reg [9:0] period, // answer
    output reg done
);

    localparam IDLE = 0, SCORE = 1, WALK = 2, DOWNHILL = 3;
    reg [1:0] state;

    reg go;
    wire [25:0] score;
    wire score_done;

    reg [25:0] scores [0:1023];
    reg [25:0] worst;
    wire [25:0] limit = worst / 4;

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
        end else begin
            go <= 0;
            done <= 0;
            case (state)
                IDLE: if (start) begin
                    slide <= 150;
                    worst <= 0;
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
                    else begin
                        period <= slide;
                        done <= 1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule