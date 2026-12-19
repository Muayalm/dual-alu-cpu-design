module dmem (
    input  logic       clk,
    input  logic       reset,
    input  logic       mem_write,
    input  logic [7:0] addr,
    input  logic [7:0] write_data,
    output logic [7:0] read_data
);

    logic [7:0] memory [0:255];
    integer i;

    assign read_data = memory[addr];

    always_ff @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 256; i = i + 1)
                memory[i] <= 8'd0;
        end
        else if (mem_write)
            memory[addr] <= write_data;
    end

endmodule

