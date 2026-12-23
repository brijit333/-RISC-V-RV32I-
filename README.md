# 32-bit RISC-V RV32I Single-Cycle Processor

## 1. Project Overview

This project implements a 32-bit RISC-V RV32I Single-Cycle Processor using Verilog HDL.

The processor is designed based on the RISC-V Instruction Set Architecture (ISA). It follows a single-cycle architecture in which each instruction is executed within one clock cycle.

The design integrates essential processor components, including the Program Counter (PC), Instruction Memory, Control Unit, Register File, Arithmetic Logic Unit (ALU), Immediate Generator, Data Memory, and multiplexers.

The processor fetches instructions from instruction memory, decodes them, performs the required operations, accesses memory when necessary, and writes the results back into the register file.

A Verilog testbench was developed to verify the functionality of the processor through instruction execution, register verification, memory operations, and branch testing.

### Project Highlights

- 32-bit RISC-V RV32I architecture.
- Single-cycle processor implementation.
- Verilog-based RTL design.
- Dedicated ALU and Control Unit.
- 32 general-purpose registers.
- Instruction and data memory integration.
- Arithmetic, logical, memory, and branch operations.
- Behavioral simulation using Xilinx Vivado.
- Testbench-based functional verification.

---

## 2. Processor Specifications

| Parameter | Specification |
|---|---|
| Architecture | RISC-V RV32I |
| Processor Type | Single-Cycle |
| Data Width | 32-bit |
| Instruction Width | 32-bit |
| HDL | Verilog |
| Register File | 32 × 32-bit |
| Instruction Memory | 256 × 32-bit |
| Data Memory | 256 × 32-bit |
| ALU | 32-bit ALU |
| Immediate Formats | I, S, B, J, U |
| Simulation Tool | Xilinx Vivado |
| Verification | Verilog Testbench |

---

## 3. Overall Processor Architecture

The processor consists of different interconnected hardware components that work together to execute instructions.

### Block Diagram
 <img width="1920" height="1080" alt="block diagram" src="https://github.com/user-attachments/assets/a5c1539c-d376-45b3-ae68-1446f66610e9" />


### Architecture Explanation

The processor operates through the following stages:

**1. Instruction Fetch**

The Program Counter provides the address of the instruction. Instruction Memory fetches the corresponding 32-bit instruction.

**2. Instruction Decode**

The Control Unit decodes the opcode, funct3, and funct7 fields to identify the instruction and generate the required control signals.

**3. Operand Fetch**

The Register File reads the source operands using the rs1 and rs2 register addresses. The Immediate Generator produces the immediate value when required.

**4. Execute**

The ALU performs arithmetic, logical, comparison, or address calculation operations based on the ALU control signal.

**5. Memory Access**

For load instructions, Data Memory provides the requested data. For store instructions, it writes the register data into the selected memory location.

**6. Write Back**

The result multiplexer selects the ALU result, memory data, or PC + 4 and sends the selected value back to the destination register.

**7. PC Update**

The next PC is selected based on normal sequential execution, branch conditions, or jump instructions.

---

## 4. Functional Module Description

### 4.1 Program Counter (PC)

The Program Counter stores the address of the current instruction.

- Provides the instruction address to Instruction Memory.
- Updates on every active clock edge.
- Initializes to zero during reset.
- Receives the next address from the PC multiplexer.

The PC normally increments by 4 because each RV32I instruction occupies 32 bits.

### 4.2 Instruction Memory

Instruction Memory stores the program instructions.

- Stores 32-bit instructions.
- Uses the PC address to select an instruction.
- Supports instruction initialization using `instruct.mem`.
- Supplies instructions to the processor datapath.

The instruction is selected using:

```verilog
assign instruction = inst_memory[pc_out[9:2]];
```

### 4.3 Control Unit

The Control Unit generates the control signals required for instruction execution.

It consists of two main modules:

**Main Decoder**
- Decodes the instruction opcode.
- Generates control signals.
- Selects immediate format.
- Controls register writing and memory writing.
- Determines branch and jump selection.

**ALU Decoder**
- Decodes ALU operation fields.
- Uses ALUOp, funct3, opcode5, and funct7b5.
- Generates the 4-bit ALU control signal.

Important control signals include:

| Signal | Function |
|---|---|
| RegWrite | Enables register writing |
| MemWrite | Enables data memory writing |
| ALUSrcA | Selects ALU first operand |
| ALUSrcB | Selects ALU second operand |
| ResultSrc | Selects write-back data |
| ImmSrc | Selects immediate format |
| ALU_Ctrl | Selects ALU operation |
| PCSrc | Selects next PC address |
| Branch | Indicates branch instruction |

### 4.4 Register File

The Register File contains 32 registers, each 32 bits wide.

- Two read ports.
- One write port.
- Reads source operands using rs1 and rs2.
- Writes results into the destination register rd.
- Register x0 always reads as zero.

The register file is used to store intermediate and final results during program execution.

### 4.5 Immediate Generator

The Immediate Generator extracts and extends immediate values from the instruction.

It supports five instruction formats:

| Format | Instruction Type | Purpose |
|---|---|---|
| I-Type | ADDI, LW, JALR | Immediate operand |
| S-Type | SW | Store address offset |
| B-Type | BEQ, BNE, etc. | Branch offset |
| J-Type | JAL | Jump offset |
| U-Type | LUI, AUIPC | Upper immediate |

Sign extension is performed where required to maintain the 32-bit operand width.

### 4.6 Arithmetic Logic Unit (ALU)

The ALU performs arithmetic, logical, shift, and comparison operations.

Supported ALU operations:

| Operation | ALU Control | Function |
|---|---|---|
| ADD | 0000 | A + B |
| SUB | 0001 | A - B |
| AND | 0010 | Bitwise AND |
| OR | 0011 | Bitwise OR |
| XOR | 0100 | Bitwise XOR |
| SLL | 0101 | Shift Left Logical |
| SRL | 0110 | Shift Right Logical |
| SRA | 0111 | Shift Right Arithmetic |
| SLT | 1000 | Signed comparison |
| SLTU | 1001 | Unsigned comparison |
| PASS | 1010 | Pass operand B |

The ALU also generates:

- **Zero:** Indicates whether the ALU result is zero.
- **LessThan:** Indicates the comparison result for signed or unsigned comparison operations.

These signals are used by the Control Unit for branch decisions.

### 4.7 Data Memory

Data Memory stores and retrieves data during processor execution.

- Supports load and store operations.
- Uses the ALU result as the memory address.
- Writes data on the positive clock edge when MemWrite is enabled.
- Provides read data to the write-back multiplexer.
- Includes a debug address and output for observing memory contents.

The memory initialization file is `data.mem`.

### 4.8 Multiplexers

Multiplexers select the appropriate data depending on the control signals.

**ALU Source A MUX**
- Selects between PC and register data.

**ALU Source B MUX**
- Selects between register data and immediate data.

**Result MUX**
- Selects between ALU result, memory read data, and PC + 4.

**PC MUX**
- Selects the next PC address for sequential execution, branch, or jump operations.

### 4.9 PC Logic

Two supporting modules are used:

- `pc_logic4`: Calculates PC + 4.
- `pc_target`: Calculates the branch or jump target using PC + immediate.

---

## 5. Instruction Execution

The processor uses instruction fields to determine the operation and required operands.

### Example 1: ADDI

Instruction:

```text
ADDI x1, x0, 5
```

Execution:

1. Instruction Memory fetches the ADDI instruction.
2. Control Unit identifies it as an I-type instruction.
3. Register File reads x0, which contains zero.
4. Immediate Generator generates 5.
5. ALU performs addition.
6. Result is written into x1.

Expected result:

```text
x1 = 0 + 5 = 5
```

### Example 2: ADD

Instruction:

```text
ADD x3, x1, x2
```

Assuming:

```text
x1 = 5
x2 = 7
```

The ALU adds both register values.

Expected result:

```text
x3 = 5 + 7 = 12
```

### Example 3: SW (Store Word)

Instruction:

```text
SW x3, 0(x0)
```

Execution:

1. The register file reads x3.
2. The immediate generator generates the memory offset.
3. ALU calculates the memory address.
4. Data Memory receives the write data.
5. MemWrite enables the memory write operation.

Expected result:

```text
MEMORY[0] = 12
```

### Example 4: LW (Load Word)

Instruction:

```text
LW x8, 0(x0)
```

Execution:

1. ALU calculates the memory address.
2. Data Memory reads the stored value.
3. Result MUX selects memory data.
4. Register File writes the value into x8.

Expected result:

```text
x8 = 12
```

### Example 5: BEQ (Branch if Equal)

Instruction:

```text
BEQ x3, x9, offset
```

When both registers contain the same value, the branch condition becomes true.

The PC multiplexer selects the branch target instead of PC + 4.

This allows the processor to skip the next sequential instruction.

---

## 6. Simulation and Verification

A dedicated Verilog testbench was created to verify the functionality of the processor.

**Testbench Name:** `tb_RISC_V_Single_Cycle.v`

### Testbench Features

- Clock generation.
- Reset generation.
- Instruction memory initialization.
- Register verification.
- Memory read/write verification.
- Branch execution verification.
- PASS and FAIL counters.
- Final verification report.

### Test Program

The test program verifies the following operations:

| No. | Instruction | Expected Result |
|---:|---|---|
| 1 | ADDI x1, x0, 5 | x1 = 5 |
| 2 | ADDI x2, x0, 7 | x2 = 7 |
| 3 | ADD x3, x1, x2 | x3 = 12 |
| 4 | SUB x4, x2, x1 | x4 = 2 |
| 5 | AND x5, x1, x2 | x5 = 5 |
| 6 | OR x6, x1, x2 | x6 = 7 |
| 7 | XOR x7, x1, x2 | x7 = 2 |
| 8 | SW x3, 0(x0) | Memory[0] = 12 |
| 9 | LW x8, 0(x0) | x8 = 12 |
| 10 | ADDI x9, x0, 12 | x9 = 12 |
| 11 | BEQ x3, x9, offset | Branch taken |
| 12 | ADDI x10, x0, 42 | x10 = 42 |
| 13 | ADDI x11, x0, -1 | x11 = -1 |
| 14 | ADDI x12, x0, 1 | x12 = 1 |

### Simulation Results

The processor was simulated using Xilinx Vivado.

**Final Verification Report:**

```text
======================================
       REGISTER VERIFICATION
======================================

PASS: x0 = 0
PASS: x1 = 5
PASS: x2 = 7
PASS: x3 = 12
PASS: x4 = 2
PASS: x5 = 5
PASS: x6 = 7
PASS: x7 = 2
PASS: x8 = 12
PASS: x9 = 12
PASS: x10 = 42
PASS: x11 = 4294967295
PASS: x12 = 1

======================================
       MEMORY VERIFICATION
======================================

PASS: MEMORY[0] = 12

======================================
          FINAL TEST REPORT
======================================

TOTAL PASSED = 14
TOTAL FAILED = 0

OVERALL RESULT: ALL TESTS PASSED
======================================
```

### Verification Summary

| Parameter | Result |
|---|---:|
| Total Checks | 14 |
| Passed | 14 |
| Failed | 0 |
| Overall Result | ALL TESTS PASSED |

The simulation successfully verified arithmetic operations, logical operations, register updates, memory read/write functionality, immediate handling, and BEQ branch execution.

### Simulation Waveform

The waveform can be used to observe:

- Clock and reset signals.
- Program Counter updates.
- Instruction execution.
- ALU results.
- LED debug output.
- Register and memory operations.

<img width="1662" height="847" alt="image" src="https://github.com/user-attachments/assets/61f18894-1af8-4c92-bca9-ebc43dcf673c" />



### Simulation Console Output

The console output displays the individual register and memory verification results.

<img width="675" height="552" alt="image" src="https://github.com/user-attachments/assets/d26512f0-d2aa-4c28-8296-01d6a4cd2052" />



---

## 7. RTL Schematic

The RTL schematic represents the hardware connections between the processor modules.

It provides a structural view of how the PC, instruction memory, control unit, register file, ALU, data memory, and multiplexers are interconnected.

<img width="1620" height="607" alt="image" src="https://github.com/user-attachments/assets/32b682eb-370a-4f33-9a48-83aa782718e5" />

---

## 8. Project Folder Structure

```text
RISCV_CORE-RV32I/
│
├── RTL/
│   ├── ALU.v
│   ├── Control_Unit.v
│   ├── Data_Memory.v
│   ├── Extend.v
│   ├── Instruction_Memory.v
│   ├── mux_pc.v
│   ├── mux_alu_srca.v
│   ├── mux_alu_srcb.v
│   ├── mux_result.v
│   ├── PC.v
│   ├── pc_logic4.v
│   ├── pc_target.v
│   ├── Register_file.v
│   └── RISC_V_Single_Cycle.v
│
├── MEMORY/
│   ├── instruct.mem
│   └── data.mem
│
├── SIMULATION/
│   └── tb_RISC_V_Single_Cycle.v
│
├── Documentation/
│   ├── Simulation_Waveform.png
│   ├── Simulation_Console.png
│   └── RTL_Schematic.png
│
└── README.md
```

---

## 9. Tools and Technologies

- **Verilog HDL:** RTL design and hardware description.
- **RISC-V RV32I:** Processor instruction set architecture.
- **Xilinx Vivado:** RTL development and behavioral simulation.
- **Digital Logic Design:** Datapath, control logic, and processor architecture.
- **Functional Verification:** Testbench-based simulation and result checking.

---

## 10. How to Run the Project

1. Clone or download this repository.
2. Open Xilinx Vivado.
3. Create a new RTL project.
4. Add all Verilog files from the `RTL` folder as Design Sources.
5. Add `tb_RISC_V_Single_Cycle.v` from the `SIMULATION` folder as a Simulation Source.
6. Ensure `instruct.mem` and `data.mem` are available in the simulation working directory.
7. Set `tb_RISC_V_Single_Cycle` as the simulation top.
8. Run Behavioral Simulation.
9. Observe the waveform and verification report in the simulation console.

For synthesis and RTL schematic generation, set `RISC_V_Single_Cycle` as the top module instead of the testbench.

---

## 11. Learning Outcomes

Through this project, the following concepts were explored:

- Understanding RISC-V processor architecture.
- Designing a single-cycle processor datapath.
- Implementing an ALU using Verilog.
- Developing instruction decoding and control logic.
- Designing register files and memory modules.
- Implementing immediate generation.
- Understanding branch and jump operations.
- Integrating multiple RTL modules.
- Writing Verilog testbenches.
- Performing functional simulation and debugging.

---

## 12. Future Enhancements

- Extend verification to all implemented RV32I instructions.
- Add comprehensive testing for branch and jump instructions.
- Improve load/store memory access support.
- Perform synthesis and timing analysis.
- Explore FPGA implementation.
- Extend the design towards a pipelined RISC-V architecture.

---

## 13. Author

**Brijit Shite**

Electronics and Communication Engineering
 

---

*This project demonstrates the RTL design, integration, simulation, and functional verification of a 32-bit RISC-V Single-Cycle Processor using Verilog HDL.*
