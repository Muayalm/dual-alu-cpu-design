module pc (
    input  logic       clk,
    input  logic       reset,
    input  logic       halt,
    input  logic [7:0] next_pc,
    output logic [7:0] pc_out
);

    always_ff @(posedge clk) begin
        if (reset)
            pc_out <= 8'd0;
        else if (!halt)
            pc_out <= next_pc;
    end

endmodule

