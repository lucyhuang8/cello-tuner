module slide_score (
    input wire clk,
    input wire rst,
    input wire start,
    input wire signed [15:0] a,
    input wire signed [15:0] b,
    output reg [9:0] i,
    output reg [25:0] score,
    output reg done
);

    reg busy;
    wire signed [16:0] diff = a-b;
    wire signed [16:0] size = (diff < 0) ? -diff : diff;

    always @(posedge clk) begin
        if (rst) begin
            i <= 0;
            score <= 0;
            busy <= 0;
            done <= 0;
        end else begin
            done <= 0;
            if (start) begin
                i <= 0;
                score <= 0;
                busy <= 1;
            end else if (busy) begin
                score <= score + size;
                if (i == 999) begin
                    busy <= 0;
                    done <= 1;
                end else begin
                    i <= i + 1;
                end
            end
        end
    end
endmodule