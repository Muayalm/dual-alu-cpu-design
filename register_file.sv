module register_file (
    input  logic       clk,
    input  logic       reset,
    input  logic       reg_write,
    input  logic [2:0] read_addr1,
    input  logic [2:0] read_addr2,
    input  logic [2:0] write_addr,
    input  logic [7:0] write_data,
    output logic [7:0] read_data1,
    output logic [7:0] read_data2
);


    logic [7:0] registers [0:7];
    integer i;

    assign read_data1 = registers[read_addr1];
    assign read_data2 = registers[read_addr2];

    always_ff @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 8'd0;
        end
        else if (reg_write && write_addr != 3'd0)
            registers[write_addr] <= write_data;
    end

endmodule
