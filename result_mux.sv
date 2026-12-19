module result_mux (
    input  logic [7:0] alu1_result,
    input  logic [7:0] alu2_result,
    input  logic [7:0] mem_data,

    input  logic       alu_select,
    input  logic       mem_to_reg,

    output logic [7:0] alu_result,
    output logic [7:0] write_data
);

    assign alu_result = alu_select
                        ? alu2_result : alu1_result;

    assign write_data = mem_to_reg
                        ? mem_data : alu_result;

endmodule

