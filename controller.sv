module controller (
    input  logic         clk, reset,
    input  logic [31:12] instr,
    input  logic [3:0]   aluflags,
    output logic [1:0]   regsrc,
    output logic         regwrite,
    output logic [1:0]   immsrc,
    output logic         alusrc,
    output logic [2:0]   alucontrol,
    output logic         memwrite, memtoreg,
    output logic         pcsrc,
    output logic         shiften
);
    logic [1:0] op;
    logic [5:0] funct;
    logic [3:0] rd, cond;
    logic [1:0] flagw, flagwrite;
    logic [3:0] flags;
    logic       pcs, regw, memw, branch, aluop, condex;
    logic [9:0] controls;

    assign cond  = instr[31:28];
    assign op    = instr[27:26];
    assign funct = instr[25:20];
    assign rd    = instr[15:12];

    // Main Decoder
    always_comb
        casex (op)
            2'b00:   if (funct[5]) controls = 10'b0000101001; // DP Imm
                     else          controls = 10'b0000001001; // DP Reg
            2'b01:   if (funct[0]) controls = 10'b0001111000; // LDR
                     else          controls = 10'b1001110100; // STR
            2'b10:                 controls = 10'b0110100010; // B
            default:               controls = 10'b0000000000;
        endcase

    assign {regsrc, immsrc, alusrc, memtoreg, regw, memw, branch, aluop} = controls;
    assign shiften = (op == 2'b00) && (!funct[5]);

    // ALU Decoder
    always_comb
        if (aluop) begin
            case (funct[4:1])
                4'b0100: alucontrol = 3'b000; // ADD
                4'b0010: alucontrol = 3'b001; // SUB
                4'b1010: alucontrol = 3'b001; // CMP
                4'b0000: alucontrol = 3'b010; // AND
                4'b1100: alucontrol = 3'b011; // ORR
                4'b1101: alucontrol = 3'b100; // MOV
                default: alucontrol = 3'b000;
            endcase
            flagw[1] = funct[0];
            flagw[0] = funct[0] & (alucontrol == 3'b000 || alucontrol == 3'b001);
        end else begin
            alucontrol = 3'b000;
            flagw      = 2'b00;
        end

    assign pcs = ((rd == 4'b1111) & regw) | branch;

    // Lưu thanh ghi cờ CPSR
    always_ff @(posedge clk or posedge reset) begin
        if (reset) flags <= 4'b0;
        else begin
            if (flagwrite[1]) flags[3:2] <= aluflags[3:2];
            if (flagwrite[0]) flags[1:0] <= aluflags[1:0];
        end
    end

    // Kiểm tra điều kiện (CondCheck)
    always_comb
        case (cond)
            4'b0000: condex = flags[2];             // EQ (Z == 1)
            4'b0001: condex = ~flags[2];            // NE (Z == 0)
            4'b1110: condex = 1'b1;                 // AL (Always)
            default: condex = 1'b1;
        endcase

    assign flagwrite = flagw & {2{condex}};
    assign regwrite  = regw  & condex & (funct[4:1] != 4'b1010); // Lệnh CMP không ghi kết quả về Rd
    assign memwrite  = memw  & condex;
    assign pcsrc     = pcs   & condex;
endmodule