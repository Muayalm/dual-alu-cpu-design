module status_register (
    input  logic clk,
    input  logic reset,
    input  logic flag_write,
    input  logic cv_write,

    input  logic z_in,
    input  logic n_in,
    input  logic c_in,
    input  logic v_in,

    output logic z,
    output logic n,
    output logic c,
    output logic v
);

    always_ff @(posedge clk) begin
        if (reset) begin
            z <= 1'b0;
            n <= 1'b0;
            c <= 1'b0;
            v <= 1'b0;
        end
        else if (flag_write) begin
            z <= z_in;
            n <= n_in;

            if (cv_write) begin
                c <= c_in;
                v <= v_in;
            end
        end
    end

endmodule

