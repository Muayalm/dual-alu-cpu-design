module imem (
    input  logic [7:0]  addr,
    output logic [15:0] instruction
);

    logic [15:0] memory [0:255];

    initial begin
        $readmemh("all_instructions.hex", memory);
    end

    assign instruction = memory[addr];

endmodule

