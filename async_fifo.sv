module async_fifo #(
    parameter WIDTH=8, AW=4
) (
    input logic wclk, rclk, rst, push, pop,
    input logic [WIDTH-1:0] din,
    output logic [WIDTH-1:0] dout,
    output logic full, empty
);
    logic [WIDTH-1:0] mem [0:(1<<AW)-1];
    logic [AW:0] w, r, wg, rg;
    (* async_reg="true" *) logic [AW:0] r1,r2,w1,w2;
    (* async_reg="true" *) logic [1:0] wrst, rrst;
    wire [AW:0] wn = w + {{AW{1'b0}}, push && !full};
    wire [AW:0] rn = r + {{AW{1'b0}}, pop && !empty};
    wire [AW:0] wgn = wn ^ (wn >> 1);
    wire [AW:0] rgn = rn ^ (rn >> 1);
    assign dout = mem[r[AW-1:0]];

    always_ff @(posedge wclk or posedge rst)
        if (rst) wrst <= 3;
        else wrst <= {wrst[0],1'b0};
    always_ff @(posedge rclk or posedge rst)
        if (rst) rrst <= 3;
        else rrst <= {rrst[0],1'b0};

    always_ff @(posedge wclk)
        if (!wrst[1] && push && !full) mem[w[AW-1:0]] <= din;

    always_ff @(posedge wclk or posedge wrst[1]) begin
        if (wrst[1]) begin
            w <= 0; wg <= 0; r1 <= 0; r2 <= 0;
            full <= 1;
        end else begin
            r1 <= rg; r2 <= r1;
            w <= wn; wg <= wgn;
            full <= wgn == {~r2[AW:AW-1],r2[AW-2:0]};
        end
    end

    always_ff @(posedge rclk or posedge rrst[1]) begin
        if (rrst[1]) begin
            r <= 0; rg <= 0; w1 <= 0; w2 <= 0;
            empty <= 1;
        end else begin
            w1 <= wg; w2 <= w1;
            r <= rn; rg <= rgn;
            empty <= rgn == w2;
        end
    end
endmodule
