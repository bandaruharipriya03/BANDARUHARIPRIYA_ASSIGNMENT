// cpu.v : Simple 8-bit Mini CPU (16-bit instruction support) - fixed for ModelSim
module cpu(
    input  clk,
    input  reset,
    output [7:0] ALU_Y,
    output       ALU_Z,
    output [7:0] R0, R1, R2, R3,
    output [7:0] PC,            // expose PC for testbench/waveform
    output [15:0] INSTR_OUT     // expose currently executing instruction (instr_reg)
);

    // PC and instruction register
    reg  [7:0] pc;
    reg  [15:0] instr_reg;
    wire [15:0] instr_rom_data;

    // module-scope temporary for next-PC (must NOT be declared inside always)
    reg  [7:0] pc_next;

    // ---- decode fields from instr_reg (combinational view) ----
    wire [3:0] opcode    = instr_reg[15:12];
    wire [1:0] rd_index  = instr_reg[11:10];
    wire [1:0] rs_index  = instr_reg[9:8];
    wire [7:0] imm       = instr_reg[7:0];

    // ---- register-file connections ----
    wire [7:0] rd0, rd1;
    wire       reg_we;
    wire [7:0] reg_wd;
    wire [1:0] reg_wa;

    // expose ra/wa for regfile instantiation
    wire [1:0] ra0 = rd_index;
    wire [1:0] ra1 = rs_index;

    // ---- ALU connections ----
    // For CMPi (opcode 3) ALU b-input uses immediate, otherwise it uses rd1
    wire [7:0] alu_b = (opcode == 4'h3) ? imm : rd1;
    reg  [1:0] alu_op;
    wire [7:0] alu_y;
    wire       alu_z;

    // ---- ROM instance (combinational read) ----
    instr_rom UROM (
        .addr(pc),
        .data(instr_rom_data)
    );

    // ---- register file instance ----
    regfile UREG (
        .clk(clk),
        .we(reg_we),
        .ra0(ra0),
        .ra1(ra1),
        .wa(reg_wa),
        .wd(reg_wd),
        .rd0(rd0),
        .rd1(rd1),
        .R0(R0),
        .R1(R1),
        .R2(R2),
        .R3(R3)
    );

    // ---- ALU instance ----
    alu8 UALU (
        .a(rd0),
        .b(alu_b),
        .op(alu_op),
        .y(alu_y),
        .zflag(alu_z)
    );

    // ---- combinational assignments for regfile control ----
    assign reg_wa = rd_index;
    assign reg_we = (opcode == 4'h1) || (opcode == 4'h2); // MOVI or ADD
    assign reg_wd = (opcode == 4'h1) ? imm :
                    (opcode == 4'h2) ? alu_y : 8'h00;

    // expose ALU/PC/INSTR to top
    assign ALU_Y = alu_y;
    assign ALU_Z = alu_z;
    assign INSTR_OUT = instr_reg;
    assign PC = pc;

        reg halt;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc        <= 8'h00;
            instr_reg <= 16'h0000;
            alu_op    <= 2'b00;
            halt      <= 1'b0;
        end else if (!halt) begin
            // Latch instruction at current PC
            instr_reg <= instr_rom_data;

            // Default next PC = sequential
            pc_next = pc + 1;

            // Decode and execute current instruction
            case (opcode)
                4'h1: begin // MOVI
                    alu_op <= 2'b00;  // not used (immediate write)
                end
                4'h2: begin // ADD
                    alu_op <= 2'b00;  // ADD
                end
                4'h3: begin // CMPi
                    alu_op <= 2'b01;  // compare
                end
                4'h4: if (alu_z) pc_next = imm;  // JE
                4'h5: if (!alu_z) pc_next = imm; // JNE
                4'hF: halt <= 1'b1;              // HLT
                default: ;
            endcase

            // Update PC
            pc <= pc_next;
        end
    end



endmodule
