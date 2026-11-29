module alu (
    input  logic [31:0] a, b,
    input  logic [2:0]  alucontrol,
    output logic [31:0] result,
    output logic [3:0]  aluflags // [N, Z, C, V]
);
    logic        neg, zero, carry, overflow;
    logic [31:0] condinvb;
    logic [32:0] sum;

    assign condinvb = alucontrol[0] ? ~b : b;
    assign sum      = a + condinvb + alucontrol[0];

    always_comb
        case (alucontrol)
            3'b000: result = sum[31:0]; // ADD
            3'b001: result = sum[31:0]; // SUB / CMP
            3'b010: result = a & b;     // AND
            3'b011: result = a | b;     // ORR
            3'b100: result = b;         // MOV
            default: result = 32'b0;
        endcase

    assign neg      = result[31];
    assign zero     = (result == 32'b0);
    assign carry    = (alucontrol[2:1] == 2'b00) & sum[32];
    assign overflow = (alucontrol[2:1] == 2'b00) & ~(a[31] ^ b[31] ^ alucontrol[0]) & (a[31] ^ sum[31]);
    assign aluflags = {neg, zero, carry, overflow};
endmodule