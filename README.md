# 16-Bit Pipelined RISC Processor Design 🚀

![Verilog](https://img.shields.io/badge/Verilog-RTL-blue) ![Logisim](https://img.shields.io/badge/Simulation-Logisim-orange) ![Status](https://img.shields.io/badge/Status-Completed-success)

This repository features a complete design and implementation of a **16-bit 5-Stage Pipelined RISC Processor**. The project includes both a visual circuit design (Logisim) and a hardware description implementation (Verilog HDL).

It demonstrates advanced computer architecture concepts such as **Pipeline Hazards**, **Forwarding**, **Stalling**, and **Dynamic Branch Prediction**.

## 📂 Project Structure
* **`logisim/`**: Contains the graphical circuit design file (`.circ`).
* **`verilog/`**: Contains the RTL source code and testbenches implemented in Vivado.

## 🏗️ Architecture Overview
The processor is based on a Harvard Architecture with a simplified RISC instruction set. It operates on a 5-stage pipeline:
1. **IF** (Instruction Fetch)
2. **ID** (Instruction Decode & Early Branching)
3. **EX** (Execute & Forwarding)
4. **MEM** (Memory Access)
5. **WB** (Write Back)

### Key Features
* **Dual Implementation:** Designed visually in Logisim and implemented in Verilog RTL.
* **Pipeline Logic:** Full 5-stage pipeline with inter-stage registers.
* **Hazard Management:**
  * **Data Hazards:** Resolved via a dedicated **Forwarding Unit**.
  * **Load-Use Hazards:** Handled by a **Hazard Detection Unit** (Stall insertion).
  * **Control Hazards:** Managed by pipeline flushing logic.
* **Complex Instructions:** Supports `JAL` (Function Call) and `JR` (Return) with dedicated hardware support.

## 🛠️ Instruction Set (RISC-16)
The processor executes fixed-length 16-bit instructions:
* **Arithmetic/Logic:** `ADD`, `SUB`, `AND`, `OR`, `SLL`, `SLT`
* **Memory:** `LW` (Load Word), `SW` (Store Word)
* **Control Flow:** `BEQ`, `BNE`, `JUMP`, `JAL`, `JR`

## 📊 Verification
### 1. Logisim Simulation
The datapath was first verified visually using Logisim to ensure logical correctness of connection paths.

### 2. Verilog Simulation (Vivado)
Cycle-accurate simulation was performed to verify timing and hazard handling.
**Test Scenario:** Arithmetic operations followed by a function call (`JAL`) and return (`JR`), including a data hazard resolved by forwarding.

![Waveform Simulation](verilog/simulation/waveform_result.png)


## 🚀 How to Run

### 1. Visual Simulation (Logisim)
To view and simulate the circuit diagram, you need **Logisim Evolution** (the original Logisim may not work).

1. 📥 **Download:** Get the latest version from the official [Logisim Evolution GitHub Repository](https://github.com/logisim-evolution/logisim-evolution?tab=readme-ov-file).
2. Install and open the application.
3. Go to **File > Open** and select `logisim/cpu_logisim.circ`.
4. Enable **Simulation > Ticks Enabled** to start the processor.

### 2. RTL Simulation (Verilog)
To run the hardware simulation:

1. Open **Xilinx Vivado**.
2. Create a new project and add all files from `verilog/src` as **Design Sources**.
3. Add `verilog/tb/cpu_tb.v` as the **Simulation Source**.
4. Run **Behavioral Simulation**.


---
*Designed by [Muhammet Emin GÖK] - 2026*