// alu.v : Minimal 8-bit ALU with ADD and CMP (equality)
module alu8(
    input  [7:0] a,
    input  [7:0] b,
    input  [1:0] op,       // 00=ADD, 01=CMP(eq)
    output reg [7:0] y,
    output reg       zflag
);
    always @(*) begin
        y     = 8'h00;
        zflag = 1'b0;

        case (op)
            2'b00: begin
                y     = a + b;          // ADD
                zflag = (y == 8'h00);   // zero flag for ALU result
            end
            2'b01: begin                // CMP (eq)
                y     = 8'h00;
                zflag = (a == b);      // set zflag if equal
            end
            default: begin
                y     = 8'h00;
                zflag = 1'b0;
            end
        endcase
    end
endmodule
