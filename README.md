# RISC-V 32-Bit 5-Stage Pipelined Processor

A 32-bit 5-stage pipelined processor implementing a **RISC-V instruction subset** in Verilog HDL, developed as a Xilinx Vivado project (`chip-final-project.xpr`).

> **Note:** This design implements a subset of the RISC-V base integer ISA for behavioral simulation and educational/project use. It does **not** claim full RV32I compliance or FPGA hardware deployment.

---

## Features Verified from Source

- **5-Stage Classic Pipeline:** Instruction Fetch (`IF`), Instruction Decode (`ID`), Execute (`EX`), Memory Access (`MEM`), and Write Back (`WB`) separated by synchronous pipeline registers (`if_id_register`, `id_ex_register`, `ex_mem_register`, `mem_wb_register`).
- **Supported RISC-V Instruction Subset:**
  - **R-type (`opcode = 7'b0110011`):** `ADD`, `SUB`, `XOR`, `OR`, `AND`, `SLL`, `SRL`
  - **I-type ALU (`opcode = 7'b0010011`):** `ADDI`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`
  - **Load (`opcode = 7'b0000011`):** `LB`, `LH`, `LW`, `LBU`, `LHU`
  - **Store (`opcode = 7'b0100011`):** `SB`, `SH`, `SW`
  - **Branch (`opcode = 7'b1100011`):** `BEQ`, `BNE`, `BLT`, `BGE`
- **Data Hazard Handling (`hazard_detection_unit.v` & `register_file.v`):**
  - **EX-stage forwarding (`forwardA`, `forwardB`):** Forwards results from `EX/MEM` (`aluResult_MEM`) and `MEM/WB` (`regWriteData_WB`) to the ALU inputs, prioritizing `EX/MEM` over `MEM/WB` and ignoring writes to `x0`.
  - **Load-use hazard stalling:** Detects when an instruction in `EX` is a load (`memRead_EX`) whose `rd_EX` (`!= x0`) matches `rs1_ID` or `rs2_ID`, stalling `PC` and `IF/ID` for one cycle while inserting a bubble into `ID/EX`.
  - **Register file write-through:** Combinational read ports in `register_file` bypass `writeData` when `regWrite` is asserted for the same non-zero register being read, and `x0` is hardwired to `0`.
- **Control Hazard Handling (`branch_unit.v` & `top.v`):**
  - Assumes branches are not taken (`pc + 4` sequential fetch).
  - Resolves branch condition and target (`pc_EX + imm_b_EX`) in the `EX` stage.
  - On a taken branch (`flush_branch`), flushes `IF/ID` and `ID/EX` and updates `PC` to `branch_target`.

---

## Five Pipeline Stages

| Stage | Modules | Responsibilities |
| :--- | :--- | :--- |
| **IF** (Instruction Fetch) | `instruction_fetch_unit`, `memory` | Maintains `PC` (reset to `0`, gated by `pcWrite`), computes `pc + 4`, selects `branch_target` on taken branches, and fetches 32-bit little-endian instructions from the 512-byte instruction memory (`IMEM`). |
| **ID** (Instruction Decode) | `if_id_register`, `Decoder`, `register_file`, `hazard_detection_unit` | Latches `PC` and instruction, extracts fields (`opcode`, `rd`, `funct3`, `rs1`, `rs2`, `funct7`), sign-extends I/S/B-type immediates, reads `RF`, generates control signals, and detects load-use stalls. |
| **EX** (Execute) | `id_ex_register`, `alu`, `branch_unit`, `hazard_detection_unit` | Selects forwarded operands (`regData`, `aluResult_MEM`, or `regWriteData_WB`), selects ALU second operand (`forwardedData2`, `imm_i_EX`, or `imm_s_EX`), executes ALU operations, and evaluates branch outcomes/targets. |
| **MEM** (Memory Access) | `ex_mem_register`, `data_memory` | Latches ALU result and store data, performs byte/halfword/word reads and synchronous writes on the 128-byte little-endian `DMEM`. |
| **WB** (Write Back) | `mem_wb_register` | Latches ALU result and loaded memory data, selects `regWriteData_WB` via `memToReg_WB`, and writes back to `register_file` on `posedge clk` when `regWrite_WB` is asserted and `rd_WB != 0`. |

---

## Repository Structure

```text
.
├── .gitignore
├── README.md
├── chip-final-project.xpr                         # Xilinx Vivado project file (Vivado 2014.2, part xc7a35tcpg236-1)
├── tb_top_behav.wcfg                              # Root waveform configuration
└── chip-final-project.srcs/
    ├── sim_1/
    │   └── new/
    │       ├── tb_top.v                           # Top-level self-checking testbench
    │       └── tb_top_behav.wcfg                  # Simulation waveform configuration
    └── sources_1/
        └── new/
            ├── top.v                              # Top-level 5-stage pipeline integration
            ├── instruction_fetch_unit.v           # Program counter (PC) update logic
            ├── memory.v                           # 512-byte instruction memory (preloaded program)
            ├── if_id_register.v                   # IF/ID pipeline register (stall & flush)
            ├── Decoder.v                          # Instruction decoder and control unit
            ├── register_file.v                    # 32x32-bit register file (x0 hardwired to 0)
            ├── hazard_detection_unit.v            # Load-use stall and EX forwarding unit
            ├── id_ex_register.v                   # ID/EX pipeline register (bubble & flush)
            ├── alu.v                              # 32-bit ALU
            ├── branch_unit.v                      # Branch condition evaluator (BEQ/BNE/BLT/BGE)
            ├── ex_mem_regester.v                  # EX/MEM pipeline register (defines module ex_mem_register)
            ├── data_memory.v                      # 128-byte byte-addressable data memory
            └── mem_wb_register.v                  # MEM/WB pipeline register
```

---

## How to Open and Simulate in Vivado

1. Launch **Xilinx Vivado** (project was created in **Vivado v2014.2**).
2. Click **Open Project** and select `chip-final-project.xpr`.
3. In the **Flow Navigator** on the left, under **Simulation**, click **Run Simulation** → **Run Behavioral Simulation**.
4. Vivado will compile all 13 design files and `tb_top.v` (`xil_defaultlib.tb_top`) and run the simulation.
5. Check the **Tcl Console** for the `PASS` / `FAIL` register checks and `ALL TESTS PASSED` summary, and inspect signal waveforms in the Waveform window (optionally loading `tb_top_behav.wcfg`).

---

## Testbench & Simulation Results

### Testbench Details (`tb_top.v`)

- **Clock & Reset:** Generates a 10 ns period clock (`always #5 clk = ~clk`), holds `rst = 1` for 12 ns, then runs for 60 rising clock edges before checking architectural state.
- **Preloaded Program (`memory.v`):** Contains 28 little-endian 32-bit instructions (byte addresses `0`–`111`) exercising:
  - R-type and I-type arithmetic, logic, and shift operations
  - Data hazards resolved via EX/MEM and MEM/WB forwarding
  - `SW` / `LW`, `SB` / `LB`, and `SH` / `LH` data memory accesses (including load-use stalls)
  - `BEQ`, `BNE`, `BLT`, and `BGE` branches (both taken with pipeline flush and not-taken)
- **Initial Register State (`register_file.v`):** Initializes `mem[i] = i` for `i = 0..31` in an `initial` block for simulation.

### Verified Simulation Output

From the recorded Vivado Simulator (`xsim`, Vivado 2014.2) run of `tb_top`:

- All 20 checked registers matched expected values (`PASS`):
  - `x1 = 2`, `x6 = 17`, `x10 = 12`, `x14 = 58`, `x15 = 19`, `x16 = 8`, `x17 = 8`, `x18 = 14`, `x19 = 15`, `x20 = 0`, `x21 = 8`, `x22 = 6`, `x23 = 12`, `x24 = 12`, `x25 = 12`, `x26 = 24`, `x27 = 27`, `x28 = 7`, `x29 = 29`, `x30 = 12`
- Data memory checks at `DMEM.mem[0]`, `DMEM.mem[4]`, and `DMEM.mem[8]` all matched `8'h0c` (`12`).
- Simulation completed with **`ALL TESTS PASSED`** (`0` errors).

---

## Current Limitations

- **Partial RISC-V ISA:** Implements only a subset of RV32I. Instructions such as `SLT`, `SLTU`, `SLTI`, `SLTIU`, `SRA`, `SRAI`, `LUI`, `AUIPC`, `JAL`, `JALR`, `FENCE`, `ECALL`, `EBREAK`, and CSR instructions are not implemented.
- **Simulation-Only Verification:** Only behavioral simulation (`tb_top`) has been run. There are no XDC pin/timing constraints, synthesis/implementation reports, or FPGA hardware deployment results.
- **Hardcoded Simulation Initialization:** `memory.v` (512 bytes), `data_memory.v` (128 bytes), and `register_file.v` (`mem[i] = i`) rely on Verilog `initial` blocks rather than external `.mem`/`.hex` program loading or reset-time register clearing.
- **Signed Branch Comparison Limitation:** `BLT` and `BGE` in `branch_unit.v` inspect only `aluResult[31]` from `rs1 - rs2` without signed overflow handling, and unsigned branches (`BLTU`, `BGEU`) are not supported.
- **Small Address Space & No Exception Handling:** `IMEM` wraps on `pc[8:2]` (512 bytes) and `DMEM` wraps on `addr[6:2]` (128 bytes), with no misaligned-access checks, interrupts, or external I/O ports (`top` exposes only `clk` and `rst`).
