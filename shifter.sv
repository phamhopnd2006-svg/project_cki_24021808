module shifter (
    input  logic [31:0] rm,
    input  logic [4:0]  shamt,
    input  logic [1:0]  shtype,
    input  logic        enable,
    output logic [31:0] out
);
    always_comb
        if (!enable)
            out = rm;
        else
            case (shtype)
                2'b00: out = rm << shamt;   // LSL
                2'b01: out = rm >> shamt;   // LSR
                2'b10: out = $signed(rm) >>> shamt; // ASR
                default: out = rm;
            endcase
endmodule