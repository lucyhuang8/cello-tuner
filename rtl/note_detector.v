module note_detector (
    input wire [9:0] period,
    output reg [1:0] note, // 0=C 1=G 2=D 3=a
    output reg [9:0] target, //ideal period
    output wire flat,
    output wire sharp
);

    always @(*) begin
        if (period > 599) begin note = 0; target = 734; end
        else if (period > 400) begin note = 1; target = 490; end
        else if (period > 267) begin note = 2; target = 327; end
        else begin note = 3; target = 218; end
    end

    assign flat = period > target && (period-target)*346>target;
    assign sharp = period < target && (target-period)*346>target;
endmodule