module arm_single_cycle (
    input  logic        clk, reset,
    output logic [31:0] pc, instr,
    output logic [31:0] aluresult, writedata,
    output logic        memwrite
);
    logic [31:0] pcnext, pcplus4, pcplus8;
    logic [31:0] extimm, srca, srcb, shifted_rm, readdata, result;
    logic [3:0]  ra1, ra2, aluflags;
    logic [1:0]  regsrc, immsrc;
    logic [2:0]  alucontrol;
    logic        regwrite, alusrc, memtoreg, pcsrc, shiften;

    // Datapath nối dây trực tiếp (không cần tạo thêm module mux/flopr lẻ)
    assign pcnext    = pcsrc    ? result   : pcplus4;
    assign ra1       = regsrc[0] ? 4'b1111  : instr[19:16];
    assign ra2       = regsrc[1] ? instr[15:12] : instr[3:0];
    assign srcb      = alusrc   ? extimm   : shifted_rm;
    assign result    = memtoreg ? readdata : aluresult;

    pc_reg     pcreg_unit   (clk, reset, pcnext, pc);
    adder      pcadd1       (pc, 32'd4, pcplus4);
    adder      pcadd2       (pcplus4, 32'd4, pcplus8);
    imem       imem_unit    (pc, instr);
    regfile    rf_unit      (clk, regwrite, ra1, ra2, instr[15:12], result, pcplus8, srca, writedata);
    extend     ext_unit     (instr[23:0], immsrc, extimm);
    shifter    shift_unit   (writedata, instr[11:7], instr[6:5], shiften, shifted_rm);
    alu        alu_unit     (srca, srcb, alucontrol, aluresult, aluflags);
    dmem       dmem_unit    (clk, memwrite, aluresult, writedata, readdata);
    controller ctrl_unit    (clk, reset, instr[31:12], aluflags, regsrc, regwrite, immsrc, alusrc, alucontrol, memwrite, memtoreg, pcsrc, shiften);
endmodule