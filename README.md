# ALU, Register, and PicoComputer CPU Design (Verilog)

## 📌 Overview
This project implements a hardware system in Verilog HDL consisting of a combinational Arithmetic Logic Unit (ALU), a sequential register module, and a simplified CPU based on the picoComputer architecture. The system is designed as part of a university digital design assignment and demonstrates both combinational and sequential logic design, as well as CPU-level integration.

The project also includes simulation and synthesis top-level modules to test and integrate all components.

---

## 🧩 Components

### 🔹 ALU (alu.v)
A combinational arithmetic logic unit supporting:
- ADD, SUB, MUL, DIV
- NOT, XOR, OR, AND  
Operations are selected using a 3-bit operation code.

---

### 🔹 Register (register.v)
A sequential register module supporting:
- CLEAR
- LOAD
- INCREMENT / DECREMENT
- SHIFT LEFT / SHIFT RIGHT  
Operations are controlled via priority-based control signals.

---

### 🔹 CPU (cpu.v)
A simplified CPU implemented as a finite state machine (FSM) based on picoComputer architecture:
- 16-bit data path
- 6-bit addressing
- Supports arithmetic, data movement, input/output, and control instructions
- Uses ALU and register modules as building blocks
- Interfaces with memory module

---

### 🔹 Memory (memory.v)
- 64-word memory (16-bit words)
- Supports read/write operations
- Split into general-purpose registers and program/data space
- Initialized using a `.mif` file

---

### 🔹 Top Modules
- **top.v (simulation)**: tests ALU and register behavior
- **top.v (synthesis)**: integrates CPU, memory, clock divider, and display logic for FPGA implementation

---

## 🧪 Simulation
The system includes a testbench that:
- Exhaustively tests ALU operations
- Simulates register behavior with pseudo-random inputs
- Prints signal changes over time

---

## ⚙️ FPGA Integration (Optional)
Designed for FPGA boards (Cyclone III / Cyclone V):
- Clock divider for 1 Hz operation
- Button and switch input handling
- LED and seven-segment display output
- PC and SP register visualization

---

## 🛠️ Features
- Combinational and sequential logic design
- FSM-based CPU architecture
- Modular Verilog structure
- Memory-mapped system design
- Hardware simulation and synthesis support

---

## 🎯 Purpose
This project demonstrates:
- Digital system design in Verilog
- CPU architecture fundamentals
- FSM-based control logic
- Hardware simulation and FPGA synthesis workflows

---
## Project Specification

The full assignment requirements are available here:
[Project Specification (PDF)](./Postavka.pdf)
