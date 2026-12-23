`timescale 1ns / 1ps

module tb_RISC_V_Single_Cycle;

    reg clk;
    reg reset;
    reg [6:0] sw;
    wire [15:0] led;

    integer i;
    integer pass_count;
    integer fail_count;

    // Instantiate your processor
    RISC_V_Single_Cycle uut (
        .clk(clk),
        .reset(reset),
        .sw(sw),
        .led(led)
    );

    // Clock generation: 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // =========================================
    // INSTRUCTION GENERATION FUNCTIONS
    // =========================================

    // ADDI
    function [31:0] ADDI;
        input [4:0] rd, rs1;
        input [11:0] imm;
        begin
            ADDI = {imm, rs1, 3'b000, rd, 7'b0010011};
        end
    endfunction

    // R-type instructions
    function [31:0] R_TYPE;
        input [4:0] rd, rs1, rs2;
        input [2:0] funct3;
        input [6:0] funct7;
        begin
            R_TYPE = {funct7, rs2, rs1, funct3, rd, 7'b0110011};
        end
    endfunction

    // SW
    function [31:0] SW;
        input [4:0] rs2, rs1;
        input [11:0] imm;
        begin
            SW = {imm[11:5], rs2, rs1, 3'b010,
                  imm[4:0], 7'b0100011};
        end
    endfunction

    // LW
    function [31:0] LW;
        input [4:0] rd, rs1;
        input [11:0] imm;
        begin
            LW = {imm, rs1, 3'b010, rd, 7'b0000011};
        end
    endfunction

    // BEQ
    function [31:0] BEQ;
        input [4:0] rs1, rs2;
        input [12:0] imm;
        begin
            BEQ = {imm[12], imm[10:5], rs2, rs1,
                   3'b000, imm[4:1], imm[11], 7'b1100011};
        end
    endfunction

    // =========================================
    // CHECK REGISTER
    // =========================================

    task check_reg;
        input [4:0] reg_num;
        input [31:0] expected;
        reg [31:0] actual;
        begin
            actual = uut.registers.Register[reg_num];

            if (actual === expected) begin
                $display("PASS: x%0d = %0d (0x%h)",
                         reg_num, actual, actual);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: x%0d | Expected = %0d | Actual = %0d",
                         reg_num, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =========================================
    // CHECK MEMORY
    // =========================================

    task check_mem;
        input [7:0] addr;
        input [31:0] expected;
        reg [31:0] actual;
        begin
            actual = uut.dmem.mem[addr];

            if (actual === expected) begin
                $display("PASS: MEMORY[%0d] = %0d",
                         addr, actual);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: MEMORY[%0d] | Expected = %0d | Actual = %0d",
                         addr, expected, actual);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // =========================================
    // MAIN TEST
    // =========================================

    initial begin

        pass_count = 0;
        fail_count = 0;
        sw = 0;
        reset = 1;

        $dumpfile("RISC_V_Single_Cycle.vcd");
        $dumpvars(0, tb_RISC_V_Single_Cycle);

        $display("");
        $display("======================================");
        $display("   RISC-V SINGLE CYCLE TESTBENCH");
        $display("======================================");

        // Wait for memory initialization
        #2;

        // Initialize instruction memory
        // PC = 0, 4, 8, 12, ...

        uut.imem.inst_memory[0] =
            ADDI(5'd1, 5'd0, 12'd5);

        uut.imem.inst_memory[1] =
            ADDI(5'd2, 5'd0, 12'd7);

        uut.imem.inst_memory[2] =
            R_TYPE(5'd3, 5'd1, 5'd2, 3'b000, 7'b0000000);

        uut.imem.inst_memory[3] =
            R_TYPE(5'd4, 5'd2, 5'd1, 3'b000, 7'b0100000);

        uut.imem.inst_memory[4] =
            R_TYPE(5'd5, 5'd1, 5'd2, 3'b111, 7'b0000000);

        uut.imem.inst_memory[5] =
            R_TYPE(5'd6, 5'd1, 5'd2, 3'b110, 7'b0000000);

        uut.imem.inst_memory[6] =
            R_TYPE(5'd7, 5'd1, 5'd2, 3'b100, 7'b0000000);

        uut.imem.inst_memory[7] =
            SW(5'd3, 5'd0, 12'd0);

        uut.imem.inst_memory[8] =
            LW(5'd8, 5'd0, 12'd0);

        uut.imem.inst_memory[9] =
            ADDI(5'd9, 5'd0, 12'd12);

        // BEQ x3, x9, +8
        uut.imem.inst_memory[10] =
            BEQ(5'd3, 5'd9, 13'd8);

        // This instruction should be skipped
        uut.imem.inst_memory[11] =
            ADDI(5'd10, 5'd0, 12'd99);

        // Branch target: PC = 48
        uut.imem.inst_memory[12] =
            ADDI(5'd10, 5'd0, 12'd42);

        uut.imem.inst_memory[13] =
            ADDI(5'd11, 5'd0, 12'hFFF);

        uut.imem.inst_memory[14] =
            ADDI(5'd12, 5'd0, 12'd1);

        // Initialize data memory
        uut.dmem.mem[0] = 32'd0;

        // Apply reset for two clock cycles
        repeat (2) @(posedge clk);

        @(negedge clk);
        reset = 0;

        $display("");
        $display("RESET RELEASED");
        $display("Starting instruction execution...");
        $display("");

        // Execute 15 instructions
        for (i = 0; i < 15; i = i + 1) begin

            @(posedge clk);
            #1;

            $display("Time=%0t | PC=%h | Instruction=%h",
                     $time, uut.pc_out, uut.instruction);

        end

        // =====================================
        // VERIFY RESULTS
        // =====================================

        #2;

        $display("");
        $display("======================================");
        $display("       REGISTER VERIFICATION");
        $display("======================================");

        check_reg(5'd0,  32'd0);
        check_reg(5'd1,  32'd5);
        check_reg(5'd2,  32'd7);
        check_reg(5'd3,  32'd12);
        check_reg(5'd4,  32'd2);
        check_reg(5'd5,  32'd5);
        check_reg(5'd6,  32'd7);
        check_reg(5'd7,  32'd2);
        check_reg(5'd8,  32'd12);
        check_reg(5'd9,  32'd12);

        // x10 should be 42 because BEQ skipped 99
        check_reg(5'd10, 32'd42);

        check_reg(5'd11, 32'hFFFFFFFF);
        check_reg(5'd12, 32'd1);

        // =====================================
        // MEMORY VERIFICATION
        // =====================================

        $display("");
        $display("======================================");
        $display("       MEMORY VERIFICATION");
        $display("======================================");

        check_mem(8'd0, 32'd12);

        // =====================================
        // FINAL REPORT
        // =====================================

        $display("");
        $display("======================================");
        $display("          FINAL TEST REPORT");
        $display("======================================");

        $display("TOTAL PASSED = %0d", pass_count);
        $display("TOTAL FAILED = %0d", fail_count);

        if (fail_count == 0)
            $display("OVERALL RESULT: ALL TESTS PASSED");
        else
            $display("OVERALL RESULT: SOME TESTS FAILED");

        $display("======================================");

        $finish;
    end

endmodule
