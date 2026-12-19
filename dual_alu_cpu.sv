module dual_alu_cpu (
    input  logic        clk,
    input  logic        reset,

    output logic [7:0]  debug_pc,
    output logic        halted,
    output logic [63:0] debug_registers,
    output logic [3:0]  debug_flags,
    output logic [7:0]  debug_dmem0,
    output logic        debug_alu_select
);

    logic [7:0] pc_out, next_pc;
    logic [15:0] instruction;

    logic [3:0] opcode;
    logic [2:0] rd, ra, rb;
    logic [2:0] read_addr2;

    logic [7:0] imm6, imm8;
    logic [7:0] read_data1, read_data2;
    logic [7:0] alu_b;

    logic reg_write, mem_write, mem_to_reg;
    logic alu_src, alu_select;
    logic branch, jump, flag_write, cv_write;
    logic halt, illegal;

    logic [1:0] alu1_control;
    logic [2:0] alu2_control;

    logic [7:0] alu1_result, alu2_result;
    logic [7:0] alu_result, write_data;
    logic [7:0] mem_data;

    logic z1, n1, c1, v1;
    logic z2, n2;
    logic z, n, c, v;

    logic branch_taken;
    logic stopped;

    // Instruction fields
    assign opcode = instruction[15:12];
    assign rd = instruction[11:9];
    assign ra = instruction[8:6];
    assign rb = instruction[5:3];

    // Sign extension
    assign imm6 = {{2{instruction[5]}},
                    instruction[5:0]};

    assign imm8 = instruction[7:0];

    // Operand selection
    assign read_addr2 =
        (branch || mem_write) ? rd : rb;

    assign alu_b =
        alu_src ? imm6 : read_data2;

    assign stopped = halt || illegal;

    // Program Counter
    pc u_pc (
        .clk(clk),
        .reset(reset),
        .halt(stopped),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    // Instruction Memory
    imem u_imem (
        .addr(pc_out),
        .instruction(instruction)
    );

    // Control Unit
    control_unit u_control (
        .instruction(instruction),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .alu1_control(alu1_control),
        .alu2_control(alu2_control),
        .alu_select(alu_select),
        .branch(branch),
        .jump(jump),
        .flag_write(flag_write),
        .cv_write(cv_write),
        .halt(halt),
        .illegal(illegal)
    );

    // Register File
    register_file u_rf (
        .clk(clk),
        .reset(reset),
        .reg_write(reg_write && !stopped),
        .read_addr1(ra),
        .read_addr2(read_addr2),
        .write_addr(rd),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ALU-1
    alu1 u_alu1 (
        .a(read_data1),
        .b(alu_b),
        .alu_control(alu1_control),
        .result(alu1_result),
        .z(z1),
        .n(n1),
        .c(c1),
        .v(v1)
    );

    // ALU-2
    alu2 u_alu2 (
        .a(read_data1),
        .b(alu_b),
        .alu_control(alu2_control),
        .result(alu2_result),
        .z(z2),
        .n(n2)
    );

    // Data Memory
    dmem u_dmem (
        .clk(clk),
        .reset(reset),
        .mem_write(mem_write && !stopped),
        .addr(alu1_result),
        .write_data(read_data2),
        .read_data(mem_data)
    );

    // Result Multiplexers
    result_mux u_mux (
        .alu1_result(alu1_result),
        .alu2_result(alu2_result),
        .mem_data(mem_data),
        .alu_select(alu_select),
        .mem_to_reg(mem_to_reg),
        .alu_result(alu_result),
        .write_data(write_data)
    );

    // Status Register
    status_register u_status (
        .clk(clk),
        .reset(reset),
        .flag_write(flag_write && !stopped),
        .cv_write(cv_write),
        .z_in(alu_select ? z2 : z1),
        .n_in(alu_select ? n2 : n1),
        .c_in(c1),
        .v_in(v1),
        .z(z),
        .n(n),
        .c(c),
        .v(v)
    );

    // Branch conditions using ALU-1
    always_comb begin
        branch_taken = 1'b0;

        if (branch) begin
            case (opcode)
                4'b1000: branch_taken = z1;
                4'b1001: branch_taken = !z1;
                4'b1010: branch_taken = n1 ^ v1;
                4'b1100: branch_taken = !(n1 ^ v1);

                default: branch_taken = 1'b0;
            endcase
        end
    end

    // Next PC calculation
    always_comb begin
        if (stopped)
            next_pc = pc_out;
        else if (jump)
            next_pc = pc_out + imm8;
        else if (branch_taken)
            next_pc = pc_out + imm6;
        else
            next_pc = pc_out + 8'd1;
    end

    // Debug outputs
    assign debug_pc = pc_out;
    assign halted = halt;
    assign debug_flags = {v, c, n, z};
    assign debug_alu_select = alu_select;

    assign debug_registers = {
        u_rf.registers[7],
        u_rf.registers[6],
        u_rf.registers[5],
        u_rf.registers[4],
        u_rf.registers[3],
        u_rf.registers[2],
        u_rf.registers[1],
        u_rf.registers[0]
    };

    assign debug_dmem0 = u_dmem.memory[0];

endmodule



