`timescale 1ns/1ps
module tb_cpu;

    reg clk;
    reg reset;

    wire [7:0] ALU_Y, R0, R1, R2, R3;
    wire       ALU_Z;
    wire [7:0] PC;
    wire [15:0] INSTR;

    cpu UUT (
        .clk(clk),
        .reset(reset),
        .ALU_Y(ALU_Y),
        .ALU_Z(ALU_Z),
        .R0(R0),
        .R1(R1),
        .R2(R2),
        .R3(R3),
        .PC(PC),
        .INSTR_OUT(INSTR)
    );

    initial begin
        clk = 0;
        forever #5clk = ~clk; // 10 ns period
    end

    initial begin
        reset = 1;
        #25;
        reset = 0;
        
    end

    // Run long enough to see program complete
    initial begin
        #400;   // adjust if you want more cycles
        $display("Simulation finished at %0t", $time);
        $finish;
    end
   initial begin
    $monitor("%0t clk=%b reset=%b PC=%h INSTR=%h ALU_Y=%h ALU_Z=%b R0=%h R1=%h R2=%h R3=%h",
             $time, clk, reset,
             UUT.PC, UUT.INSTR_OUT,
             UUT.ALU_Y, UUT.ALU_Z,
             UUT.R0, UUT.R1, UUT.R2, UUT.R3);
end


endmodule
