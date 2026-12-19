module alu2 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [2:0] alu_control,
    output logic [7:0] result,
    output logic z,
    output logic n
);

    always_comb begin
        case (alu_control)

            3'b000: result = a & b; // AND

            3'b001: result = a | b; // OR

            3'b010: result = a ^ b; // XOR

            3'b011: result = ~a;    // NOT

            3'b100: result = a << b[2:0]; // SLL

            3'b101: result = a >> b[2:0]; // SRL

            3'b110: result = $signed(a) >>> b[2:0]; // SRA

            default: result = 8'd0;

        endcase

        z = (result == 8'd0);
        n = result[7];
    end

endmodule

