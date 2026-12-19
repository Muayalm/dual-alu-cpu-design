module control_unit (
    input  logic [15:0] instruction,

    output logic       reg_write,
    output logic       mem_write,
    output logic       mem_to_reg,
    output logic       alu_src,
    output logic [1:0] alu1_control,
    output logic [2:0] alu2_control,
    output logic       alu_select,
    output logic       branch,
    output logic       jump,
    output logic       flag_write,
    output logic       cv_write,
    output logic       halt,
    output logic       illegal
);

    logic [3:0] opcode;
    logic [2:0] func;

    assign opcode = instruction[15:12];
    assign func   = instruction[2:0];

    always_comb begin

        // Default control signals
        reg_write    = 1'b0;
        mem_write    = 1'b0;
        mem_to_reg   = 1'b0;
        alu_src      = 1'b0;
        alu1_control = 2'b00;
        alu2_control = 3'b000;
        alu_select   = 1'b0;
        branch       = 1'b0;
        jump         = 1'b0;
        flag_write   = 1'b0;
        cv_write     = 1'b0;
        halt         = 1'b0;
        illegal      = 1'b0;

        case (opcode)

            4'b0000: begin
                case (func)

                    3'b000: begin // ADD
                        reg_write = 1;
                        flag_write = 1;
                        cv_write = 1;
                        alu1_control = 2'b00;
                    end

                    3'b010: begin // SUB
                        reg_write = 1;
                        flag_write = 1;
                        cv_write = 1;
                        alu1_control = 2'b01;
                    end

                    3'b100: begin // AND
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b000;
                    end

                    3'b101: begin // OR
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b001;
                    end

                    3'b110: begin // XOR
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b010;
                    end

                    3'b111: begin // NOT
                        if (instruction[5:3] == 3'b000) begin
                            reg_write = 1;
                            flag_write = 1;
                            alu_select = 1;
                            alu2_control = 3'b011;
                        end
                        else
                            illegal = 1;
                    end

                    default: illegal = 1;

                endcase
            end

            4'b0001: begin
                case (func)

                    3'b000: begin // SLL
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b100;
                    end

                    3'b001: begin // SRL
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b101;
                    end

                    3'b010: begin // SRA
                        reg_write = 1;
                        flag_write = 1;
                        alu_select = 1;
                        alu2_control = 3'b110;
                    end

                    3'b011: begin // SLT
                        reg_write = 1;
                        flag_write = 1;
                        alu1_control = 2'b10;
                    end

                    default: illegal = 1;

                endcase
            end

            4'b0100: begin // ADDI
                reg_write = 1;
                alu_src = 1;
                flag_write = 1;
                cv_write = 1;
                alu1_control = 2'b00;
            end

            4'b1011: begin // LW
                reg_write = 1;
                mem_to_reg = 1;
                alu_src = 1;
                alu1_control = 2'b00;
            end

            4'b1111: begin // SW
                mem_write = 1;
                alu_src = 1;
                alu1_control = 2'b00;
            end

            4'b1000, // BEQ
            4'b1001, // BNE
            4'b1010, // BLT
            4'b1100: begin // BGE
                branch = 1;
                alu1_control = 2'b01;
            end

            4'b0010: begin // J
                if (instruction[11:8] == 4'b0000)
                    jump = 1;
                else
                    illegal = 1;
            end

            4'b0011: begin // HALT
                if (instruction == 16'h3000)
                    halt = 1;
                else
                    illegal = 1;
            end

            default: illegal = 1;

        endcase
    end

endmodule

