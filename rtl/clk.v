module clk_divider(
    input clk,
    output reg clkOut
);
reg [25:0] count = 0;


always @(posedge clk)
begin
    count <= count + 1;
    if (count == 20000000) begin  // Generates ~1 Hz clock
        clkOut <= ~clkOut;
        count <= 0;
    end
end
endmodule

