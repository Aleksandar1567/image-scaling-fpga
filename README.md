# Image Scaling FPGA Accelerator

A hardware-accelerated image scaling system implemented on an Intel/Altera FPGA (Cyclone V DE1-SoC), developed as part of the DVS 23/24 project. The system uses a DMA-based accelerator to perform linear interpolation scaling directly in hardware, offloading computation from the embedded processor.

---

## Overview

The accelerator implements a linear scaling function in VHDL and integrates into a Qsys (Platform Designer) system via an Avalon-MM interface. The host software communicates with the hardware accelerator through a DMA engine, enabling high-throughput image data transfers between memory and the custom IP core.

**Target board:** DE1-SoC (Cyclone V)  
**Tools:** Intel Quartus Prime, Qsys / Platform Designer, ModelSim, NIOS II EDS

---

## Repository Structure

```
image-scaling-fpga/
├── DMA_Accelerator_project/         # Main Quartus project
│   ├── acc_linear_function.vhd      # Core VHDL accelerator logic
│   ├── acc_linear_function_hw.tcl   # Qsys component descriptor
│   ├── DMA_Accelerator_Example_System.qsys   # Platform Designer system
│   ├── DMA_Accelerator_Example_top.bdf       # Top-level block diagram
│   ├── DMA_Accelerator_Example_System.qpf    # Quartus project file
│   ├── DMA_Accelerator_Example_System.qsf    # Pin assignments & settings
│   ├── pin_assign_de1soc.tcl        # TCL script for pin assignments
│   ├── c5_pin_model_dump.txt        # Cyclone V pin model reference
│   ├── software/                    # Embedded C software (NIOS II)
│   ├── simulation/modelsim/         # ModelSim simulation files
│   ├── output_files/                # Compiled bitstream & reports
│   └── db/ incremental_db/         # Quartus incremental compilation DB
├── modelsim/                        # Standalone ModelSim testbench files
└── postavka/                        # Initial project setup files
```

---

## How It Works

1. **VHDL core** (`acc_linear_function.vhd`) implements the pixel scaling logic using linear interpolation.
2. **Qsys system** integrates the custom IP with a NIOS II processor, DMA controller, on-chip memory, and SDRAM controller.
3. **Software** running on NIOS II initiates DMA transfers, sending input image data to the accelerator and reading back the scaled result.
4. **Top-level BDF** connects the Qsys system to DE1-SoC board peripherals (SDRAM, I/O).

---

## Getting Started

### Prerequisites

- Intel Quartus Prime (tested with version compatible with Cyclone V)
- ModelSim-Altera for simulation
- NIOS II EDS (for software compilation)
- DE1-SoC development board

### Build & Program

1. Open `DMA_Accelerator_project/DMA_Accelerator_Example_System.qpf` in Quartus Prime.
2. Run **Analysis & Synthesis**, then **Fitter**, then **Assembler** (or use **Start Compilation**).
3. Program the `.sof` bitstream from `output_files/` to the DE1-SoC via JTAG.
4. Compile and load the NIOS II software from the `software/` directory using the NIOS II EDS.

### Simulation

ModelSim testbenches are located in `simulation/modelsim/` and `modelsim/`. Open the project in ModelSim and run the simulation scripts to verify the accelerator behavior before hardware synthesis.

---

## Pin Assignments

Pin assignments for the DE1-SoC are defined in `DMA_Accelerator_Example_System.qsf` and can be re-applied using the TCL script:

```
quartus_sh -t pin_assign_de1soc.tcl
```

---

## Authors

**Aleksandar1567** — Hardware design, system integration, software

---

## License

This project is private. All rights reserved.
