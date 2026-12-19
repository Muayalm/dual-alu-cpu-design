`timescale 1ns / 1ps

module tb_directed_tests;

    logic clk = 0;
    logic reset;

    wire [7:0] debug_pc;
    wire halted;
    wire [63:0] debug_registers;
    wire [3:0] debug_flags;
    wire [7:0] debug_dmem0;
    wire debug_alu_select;

    integer passed = 0;
    integer failed = 0;

    dual_alu_cpu dut (
        .clk(clk),
        .reset(reset),
        .debug_pc(debug_pc),
        .halted(halted),
        .debug_registers(debug_registers),
        .debug_flags(debug_flags),
        .debug_dmem0(debug_dmem0),
        .debug_alu_select(debug_alu_select)
    );

    always #5 clk = ~clk;

    // R-type instruction encoding
    function automatic [15:0] r_inst(
        input [3:0] op,
        input [2:0] rd, ra, rb, func
    );
        r_inst = {op, rd, ra, rb, func};
    endfunction

    // I-type instruction encoding
    function automatic [15:0] i_inst(
        input [3:0] op,
        input [2:0] rd, ra,
        input [5:0] imm
    );
        i_inst = {op, rd, ra, imm};
    endfunction

    // Reset processor
    task automatic reset_cpu;
        begin
            @(negedge clk);
            reset = 1;
            @(posedge clk);
            #1;
            @(negedge clk);
            reset = 0;
        end
    endtask

    // Execute one instruction
    task automatic execute(input [15:0] instr);
        begin
            dut.u_imem.memory[debug_pc] = instr;
            @(posedge clk);
            #1;
            @(negedge clk);
        end
    endtask

    // Compare expected and observed values
    task automatic check_value(
        input string name,
        input [31:0] actual,
        input [31:0] expected
    );
        begin
            if (actual === expected) begin
                passed = passed + 1;
                $display("PASS: %s | expected=%h actual=%h",
                         name, expected, actual);
            end
            else begin
                failed = failed + 1;
                $display("FAIL: %s | expected=%h actual=%h",
                         name, expected, actual);
            end
        end
    endtask

    function automatic [7:0] reg_value(
        input integer index
    );
        reg_value = debug_registers[index*8 +: 8];
    endfunction

    initial begin
        reset = 1;

        // ADDI
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd5));
        check_value("ADDI", reg_value(1), 5);

        execute(i_inst(4'h4, 2, 0, 6'd3));

        // ADD
        execute(r_inst(4'h0, 3, 1, 2, 0));
        check_value("ADD", reg_value(3), 8);
        check_value("ADD flags", debug_flags, 0);

        // SUB
        execute(r_inst(4'h0, 3, 1, 2, 2));
        check_value("SUB", reg_value(3), 2);
        check_value("SUB no borrow", debug_flags, 4);

        // AND
        execute(r_inst(4'h0, 3, 1, 2, 4));
        check_value("AND", reg_value(3), 1);
        check_value("AND preserves C", debug_flags, 4);

        // OR
        execute(r_inst(4'h0, 3, 1, 2, 5));
        check_value("OR", reg_value(3), 7);

        // XOR
        execute(r_inst(4'h0, 3, 1, 2, 6));
        check_value("XOR", reg_value(3), 6);

        // NOT
        execute(r_inst(4'h0, 3, 1, 0, 7));
        check_value("NOT", reg_value(3), 8'hFA);

        // SLL
        execute(r_inst(4'h1, 3, 1, 2, 0));
        check_value("SLL", reg_value(3), 40);

        // SRL
        execute(r_inst(4'h1, 3, 3, 2, 1));
        check_value("SRL", reg_value(3), 5);

        // Negative immediate
        execute(i_inst(4'h4, 4, 0, 6'h38));
        check_value("Negative immediate", reg_value(4), 8'hF8);

        // SRA
        execute(r_inst(4'h1, 3, 4, 2, 2));
        check_value("SRA negative", reg_value(3), 8'hFF);

        // SLT signed
        execute(r_inst(4'h1, 3, 4, 1, 3));
        check_value("SLT negative vs positive", reg_value(3), 1);

        execute(r_inst(4'h1, 3, 1, 4, 3));
        check_value("SLT positive vs negative", reg_value(3), 0);

        // SW and LW
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd15));
        execute(i_inst(4'hF, 1, 0, 6'd0));
        check_value("SW", debug_dmem0, 15);

        execute(i_inst(4'hB, 2, 0, 6'd0));
        check_value("LW", reg_value(2), 15);

        // BEQ taken
        reset_cpu();
        execute(i_inst(4'h8, 0, 0, 6'd2));
        check_value("BEQ taken", debug_pc, 2);

        // BEQ not taken
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd1));
        execute(i_inst(4'h8, 1, 0, 6'd2));
        check_value("BEQ not taken", debug_pc, 2);

        // BNE taken
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd1));
        execute(i_inst(4'h9, 1, 0, 6'd2));
        check_value("BNE taken", debug_pc, 3);

        // BNE not taken
        reset_cpu();
        execute(i_inst(4'h9, 0, 0, 6'd2));
        check_value("BNE not taken", debug_pc, 1);

        // BLT taken
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'h3F));
        execute(i_inst(4'hA, 0, 1, 6'd2));
        check_value("BLT signed taken", debug_pc, 3);

        // BLT not taken
        reset_cpu();
        execute(i_inst(4'hA, 0, 0, 6'd2));
        check_value("BLT not taken", debug_pc, 1);

        // BGE taken
        reset_cpu();
        execute(i_inst(4'hC, 0, 0, 6'd2));
        check_value("BGE taken", debug_pc, 2);

        // BGE not taken
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'h3F));
        execute(i_inst(4'hC, 0, 1, 6'd2));
        check_value("BGE not taken", debug_pc, 2);

        // JUMP
        reset_cpu();
        execute(16'h2005);
        check_value("J positive offset", debug_pc, 5);

        execute(16'h20FE);
        check_value("J negative offset", debug_pc, 3);

        // HALT
        reset_cpu();
        execute(16'h3000);
        check_value("HALT signal", halted, 1);
        check_value("HALT PC", debug_pc, 0);

        repeat (3) @(negedge clk);
        check_value("HALT holds PC", debug_pc, 0);

        // r0 protection
        reset_cpu();
        execute(i_inst(4'h4, 0, 0, 6'd5));
        check_value("r0 write protection", reg_value(0), 0);
        check_value("r0 flags still update", debug_flags, 0);

        // Carry
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'h3F));
        execute(i_inst(4'h4, 1, 1, 6'd1));
        check_value("Carry result", reg_value(1), 0);
        check_value("Carry flags", debug_flags, 5);

        // Borrow
        execute(i_inst(4'h4, 2, 0, 6'd1));
        execute(r_inst(4'h0, 3, 0, 2, 2));
        check_value("Borrow result", reg_value(3), 8'hFF);
        check_value("Borrow flags", debug_flags, 2);

        // Signed overflow
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd31));
        execute(i_inst(4'h4, 1, 1, 6'd31));
        execute(i_inst(4'h4, 1, 1, 6'd31));
        execute(i_inst(4'h4, 1, 1, 6'd31));
        execute(i_inst(4'h4, 1, 1, 6'd3));

        check_value("Overflow setup", reg_value(1), 127);

        execute(i_inst(4'h4, 1, 1, 6'd1));
        check_value("Overflow result", reg_value(1), 128);
        check_value("Overflow flags", debug_flags, 10);

        // Flag preservation
        execute(r_inst(4'h0, 2, 0, 0, 4));
        check_value("Logical preserves V", debug_flags, 9);

        execute(i_inst(4'hF, 1, 0, 6'd0));
        check_value("SW preserves flags", debug_flags, 9);

        execute(i_inst(4'hB, 2, 0, 6'd0));
        check_value("LW preserves flags", debug_flags, 9);

        // Shift boundaries
        reset_cpu();
        execute(i_inst(4'h4, 1, 0, 6'd1));
        execute(i_inst(4'h4, 2, 0, 6'd7));

        execute(r_inst(4'h1, 3, 1, 0, 0));
        check_value("SLL shift 0", reg_value(3), 1);

        execute(r_inst(4'h1, 3, 1, 2, 0));
        check_value("SLL shift 7", reg_value(3), 128);

        execute(r_inst(4'h1, 4, 3, 0, 1));
        check_value("SRL shift 0", reg_value(4), 128);

        execute(r_inst(4'h1, 4, 3, 2, 1));
        check_value("SRL shift 7", reg_value(4), 1);

        execute(r_inst(4'h1, 4, 3, 0, 2));
        check_value("SRA shift 0", reg_value(4), 128);

        execute(r_inst(4'h1, 4, 3, 2, 2));
        check_value("SRA shift 7", reg_value(4), 255);

        // Final report
        $display("--------------------------------");
        $display("DIRECTED TEST RESULTS");
        $display("Passed: %0d", passed);
        $display("Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL DIRECTED TESTS PASSED");
        else
            $fatal(1, "Directed tests failed");

        $finish;
    end

endmodule
