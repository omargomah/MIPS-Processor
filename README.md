Here is the updated `README.md` file tailored specifically for your project. It incorporates the team members, the current technical status, and the academic context for your course.

---

# MIPS 32-bit Pipelined Processor

## 📌 Project Overview
This repository contains a high-performance **5-stage Pipelined MIPS Processor** implemented in **VHDL**. Developed as a final project for the **Computer Organization** course under the supervision of **Dr. Radwa Tawfeek**, this processor demonstrates fundamental computer architecture concepts including instruction pipelining, hazard management, and static branch prediction.

The implementation is verified using **ModelSim SE-64 10.7**.



## 👥 The Team
This project was a collaborative effort by:
* [Omar Gomah](https://github.com/omargomah)
* [Abdoo Badran](https://github.com/abdoo-badran)
* [Abdullah Saied](https://github.com/AbdullahSaied52)
* [Essam](https://github.com/essam1234567890)
* [Omar Khaled](https://github.com/omarr-khaled)

## 🚀 Current Implementation Status

### ✅ Completed
* **5-Stage Pipeline:** Full implementation of **IF** (Fetch), **ID** (Decode), **EX** (Execute), **MEM** (Memory), and **WB** (Write Back) stages.
* **Hazard Detection & Resolution:** Includes a dedicated unit for **Forwarding** and **Stalling** to handle data and control hazards effectively.
* **Instruction Set (ISA):** * **R-Type:** `add`, `sub`, `and`, `or`, `slt`
    * **I-Type:** `lw`, `sw`, `beq`, `addi`
    * **J-Type:** `j` (Jump)
    * **Shifts:** Support for `sll` and `srl`.
* **Branch Prediction:** Implementation of static branch prediction to minimize pipeline flushes.
* **Integrated Design:** All components are consolidated into a single executable VHDL environment for streamlined simulation.

### ⏳ Work in Progress
* **Extended ISA:** Implementation of `jal` (Jump and Link) and `jr` (Jump Register) instructions is currently underway.
* **Testing:** Further verification of the static branch prediction logic under complex branching scenarios.

## 📁 Key Files
* **[Mips_processor_Pibline.vhd](https://github.com/omargomah/MIPS-Processor/blob/main/Mips_processor_Pibline.vhd):** The main VHDL file containing the complete structural implementation of the processor.
* **[Instruction_That_Excute.txt](https://github.com/omargomah/MIPS-Processor/blob/main/Instruction_That_Excute.txt):** Contains the test instructions and expected outputs for validation.
* **[Code_To_Adjust_Signal_In_Simulation.txt](https://github.com/omargomah/MIPS-Processor/blob/main/Code_To_Adjust_Signal_In_Simulation.txt):** Script to organize and format signals within the ModelSim wave window for better readability.
* **[Mips_Pipeline_Structure.jpeg](https://github.com/omargomah/MIPS-Processor/blob/main/Mips_Pipeline_Structure.jpeg):** The architectural diagram of our specific implementation.

## 🛠️ Simulation & Tools
1.  **Software:** ModelSim SE-64 10.7
2.  **Language:** VHDL
3.  **Setup:**
    * Load `Mips_processor_Pibline.vhd` into ModelSim.
    * Compile the project.
    * Run the simulation and use the provided `Code_To_Adjust_Signal_In_Simulation.txt` to organize your wave traces.
    * The processor will automatically fetch and execute instructions defined in the memory initialization.

---
*Developed at the Faculty of Engineering, Benha University.*
