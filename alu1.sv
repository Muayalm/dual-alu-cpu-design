module alu1 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [1:0] alu_control,
    output logic [7:0] result,
    output logic z,
    output logic n,
    output logic c,
    output logic v
);

    logic [8:0] temp;

    always_comb begin
        result = 8'd0;
        temp = 9'd0;
        c = 1'b0;
        v = 1'b0;

        case (alu_control)

            2'b00: begin // ADD
                temp = {1'b0, a} + {1'b0, b};
                result = temp[7:0];
                c = temp[8];
                v = (a[7] == b[7]) &&
                    (result[7] != a[7]);
            end

            2'b01: begin // SUB
                result = a - b;
                c = (a >= b);
                v = (a[7] != b[7]) &&
                    (result[7] != a[7]);
            end

            2'b10: begin // SLT
                result = ($signed(a) < $signed(b))
                         ? 8'd1 : 8'd0;
            end

            default: result = 8'd0;

        endcase

        z = (result == 8'd0);
        n = result[7];
    end

endmodule
