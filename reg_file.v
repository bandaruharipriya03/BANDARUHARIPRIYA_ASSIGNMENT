// regfile.v : 4x8 Register File with 2 read ports and 1 write port
module regfile(
    input         clk,
    input         we,          // write enable
    input  [1:0]  ra0,         // read address 0
    input  [1:0]  ra1,         // read address 1
    input  [1:0]  wa,          // write address
    input  [7:0]  wd,          // write data
    output [7:0]  rd0,         // read data 0
    output [7:0]  rd1,         // read data 1
    output [7:0]  R0,
    output [7:0]  R1,
    output [7:0]  R2,
    output [7:0]  R3
);

    reg [7:0] regs [0:3];
    integer i;

    // Initialize registers
    initial begin
        for (i = 0; i < 4; i = i + 1)
            regs[i] = 8'h00;
    end

    // Write port (synchronous)
    always @(posedge clk) begin
        if (we)
            regs[wa] <= wd;
    end

    // Read ports (combinational)
    assign rd0 = regs[ra0];
    assign rd1 = regs[ra1];

    // Expose all registers for debug
    assign R0 = regs[0];
    assign R1 = regs[1];
    assign R2 = regs[2];
    assign R3 = regs[3];

endmodule
