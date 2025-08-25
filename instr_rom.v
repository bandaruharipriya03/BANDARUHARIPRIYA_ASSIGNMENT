// instr_rom.v : 256 x 16 ROM
module instr_rom(
    input  [7:0] addr,
    output [15:0] data
);
    reg [15:0] mem [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 16'h0000;

        // Format: [15:12]=opcode, [11:10]=rd, [9:8]=rs, [7:0]=imm/jaddr
        // Opcodes:
        // 1 = MOVI rd, imm
        // 2 = ADD rd, rs
        // 3 = CMPi rd, imm
        // 4 = JE imm
        // 5 = JNE imm
        // F = HLT

        mem[8'h00] = 16'h1003; // MOVI R0, 3
        mem[8'h01] = 16'h1403; // MOVI R1, 3
        mem[8'h02] = 16'h2100; // ADD  R0, R1   (opcode=2, rd=0, rs=1 -> 0x2100)
        mem[8'h03] = 16'h3006; // CMPi R0, 6
        mem[8'h04] = 16'h4006; // JE   0x06
        mem[8'h05] = 16'h5000; // JNE  0x00
        mem[8'h06] = 16'hF000; // HLT
    end

    assign data = mem[addr];

endmodule
