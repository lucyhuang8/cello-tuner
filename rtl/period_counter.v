module period_counter(
    input wire clk, 
    input wire rst,
    input wire signed [15:0] sample,
    output reg [15:0] period,
    output reg valid
);
    reg signed [15:0] prev;
    reg [15:0] count;
    reg seen;

    wire rising = (prev < 0) && (sample >= 0);

    always @(posedge clk) begin
        if (rst) begin
            prev <= 0;
            count <= 0;
            seen <= 0;
            period <= 0;
            valid <= 0;
        end else begin
            prev <= sample;
            valid <= 0;

            if (rising) begin
                if (seen) begin
                    period <= count;
                    valid <= 1;
                end
                seen <= 1;
                count <= 1;
            end else begin
                count <= count+1;
            end
        end
    end
endmodule