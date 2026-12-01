# AXI4-Lite Slave with Synchronous FIFO Peripheral

### RTL Design | Functional Verification | FPGA Implementation | Power Analysis

---

## 1. Project Overview

This project presents the design and implementation of an **AXI4-Lite Slave with Synchronous FIFO Peripheral** using Verilog HDL.

The design integrates an AXI4-Lite slave register interface with a synchronous FIFO to provide processor-accessible data buffering. The AXI4-Lite interface enables register-based communication, while the FIFO core manages data storage, retrieval, and occupancy monitoring.

A dedicated control and status engine coordinates FIFO operations and monitors programmable thresholds. Additional clock-enable and sleep-control logic are incorporated to manage internal activity during idle conditions.

The complete design is verified through RTL simulation using Xilinx Vivado and implemented on the Nexys A7 FPGA development board.

## 2. Project Objectives

- Design an AXI4-Lite slave interface using Verilog HDL.
- Integrate a synchronous FIFO with the AXI4-Lite register interface.
- Implement memory-mapped control, status, threshold and data registers.
- Monitor FIFO occupancy, full and empty conditions.
- Detect and handle overflow and underflow conditions.
- Implement programmable almost-full and almost-empty thresholds.
- Incorporate clock-enable and sleep-control logic.
- Verify the design through simulation and FPGA hardware testing.
- Evaluate FPGA resource utilization, timing and power consumption.

## 3. System Architecture

The proposed architecture consists of the following functional blocks:

1. AXI4-Lite Register Interface
2. Control and Status Engine
3. Synchronous FIFO Core
4. Clock Gating Logic
5. Power Gating Logic

### Architecture Diagram

```text
              CPU / AXI Master
                     |
                     v
            AXI4-Lite Slave Interface
                     |
                     v
              Register Interface
                     |
                     v
            Control / Status Engine
                     |
             +-------+-------+
             |               |
             v               v
        Clock Gating     Power Gating
             |               |
             +-------+-------+
                     |
                     v
             Synchronous FIFO
                     |
                     v
             FIFO Status / Data
```

## 4. Design Specifications

| Parameter              | Specification        |
| ---------------------- | -------------------- |
| Communication Protocol | AXI4-Lite            |
| FIFO Type              | Synchronous FIFO     |
| FIFO Data Width        | 32 bits              |
| FIFO Depth Parameter   | 8                    |
| Hardware Platform      | Nexys A7             |
| FPGA Family            | Artix-7              |
| FPGA Device            | XC7A100T-CSG324-1    |
| HDL                    | Verilog              |
| Design Tool            | Xilinx Vivado 2024.2 |
| Simulator              | Vivado XSim          |

## 5. RTL Design Modules

The core RTL design consists of six Verilog modules.

| Verilog Module               | Function                                                                             |
| ---------------------------- | ------------------------------------------------------------------------------------ |
| `axi4_lite_sync_fifo_top.v`  | Integrates all core design modules and connects the AXI4-Lite interface to the FIFO. |
| `axi4_lite_inter_reg_file.v` | Implements AXI4-Lite register access, address decoding and register operations.      |
| `ctrl_status_engine.v`       | Generates FIFO control operations and manages status and threshold conditions.       |
| `fifo_sync_core.v`           | Implements synchronous FIFO storage, pointers, occupancy and error flags.            |
| `clock_gating.v`             | Generates activity-based clock-enable control.                                       |
| `power_gating.v`             | Generates sleep-related power-enable control.                                        |

### Core RTL Top Module

`axi4_lite_sync_fifo_top`

This is the top-level module for the proposed AXI4-Lite FIFO peripheral. It connects the register interface, control/status engine, FIFO core and power-control modules.

---

# 6. Implementation Procedure

The project supports two separate implementation flows:

- **Flow A:** RTL simulation using Vivado Simulator.
- **Flow B:** FPGA synthesis, implementation and hardware testing on Nexys A7.

These flows use different top modules and different source-file requirements.

## FLOW A — RTL Simulation Using Xilinx Vivado

### A.1 Required Verilog Files

Add the following files to the Vivado project.

**Design Sources**

```text
rtl/
├── axi4_lite_sync_fifo_top.v
├── axi4_lite_inter_reg_file.v
├── ctrl_status_engine.v
├── clock_gating.v
├── power_gating.v
└── fifo_sync_core.v
```

**Simulation Sources**

```text
simulation/
└── testbench/
    └── axi4_lite_sync_fifo_top_tb.v
```

### A.2 Simulation Top Module

Set the simulation top module to:

`axi4_lite_sync_fifo_top_tb`

The testbench instantiates the actual design top module:

`axi4_lite_sync_fifo_top`

### A.3 Vivado Simulation Steps

**Step 1 – Create a Vivado Project**

1. Open Xilinx Vivado 2024.2.
2. Select **Create Project**.
3. Enter the project name and location.
4. Select RTL Project.
5. Select the target FPGA device:
   - Family: Artix-7
   - Device: XC7A100T
   - Package: CSG324
   - Speed Grade: -1

**Step 2 – Add Design Sources**

1. Select Add Sources.
2. Choose Add or Create Design Sources.
3. Add all six Verilog files from the `rtl/` directory.
4. Complete the source addition process.

**Step 3 – Add Simulation Sources**

1. Select Add Sources.
2. Choose Add or Create Simulation Sources.
3. Add `axi4_lite_sync_fifo_top_tb.v`.
4. Verify that all required design modules are available.

**Step 4 – Set the Simulation Top**

In the Simulation Sources hierarchy, select:

`axi4_lite_sync_fifo_top_tb`

Set it as the simulation top module.

**Step 5 – Run Behavioral Simulation**

1. Open Simulation.
2. Select Run Simulation.
3. Choose Run Behavioral Simulation.
4. Observe the simulation waveform.
5. Check the testbench output in the Tcl Console.

**Step 6 – Verify Functional Operation**

Verify the following operations:

- Reset operation
- AXI4-Lite register read and write
- FIFO data write and read
- FIFO data ordering
- FIFO full and empty conditions
- Overflow and underflow detection
- Threshold programming
- Almost-full and almost-empty conditions
- Clock-enable behavior
- Sleep and wake-up operation

**Step 7 – Save Simulation Results**

Save the simulation output and waveform screenshots in:

```text
simulation/
├── simulation_logs/
│   └── simulation_log.txt
└── waveforms/
    └── waveform.png
```

---

## FLOW B — FPGA Implementation on Nexys A7

This flow implements the complete design on the physical Nexys A7 development board.

Unlike the simulation flow, this implementation includes additional FPGA support modules for interfacing with the board switches, buttons, LEDs and seven-segment display.

### B.1 Required Verilog Files

**1. Core RTL Design Modules**

```text
rtl/
├── axi4_lite_sync_fifo_top.v
├── axi4_lite_inter_reg_file.v
├── ctrl_status_engine.v
├── clock_gating.v
├── power_gating.v
└── fifo_sync_core.v
```

**2. FPGA Support Modules**

```text
fpga/
├── nexys4_fifo_manual.v
├── axi_simple_master.v
├── button_pulse.v
└── hex_display.v
```

**3. FPGA Constraints File**

```text
fpga/
└── constraints/
    └── nexys_a7.xdc
```

### B.2 FPGA Top Module

Set the FPGA synthesis top module to:

`nexys4_fifo_manual`

This module acts as the hardware-level top module and connects the internal AXI4-Lite FIFO peripheral to the Nexys A7 board interface.

### B.3 FPGA Support Module Description

| Module                 | Function                                                                  |
| ---------------------- | ------------------------------------------------------------------------- |
| `nexys4_fifo_manual.v` | Top-level FPGA wrapper connecting the design to board inputs and outputs. |
| `axi_simple_master.v`  | Generates AXI4-Lite transactions for manual hardware testing.             |
| `button_pulse.v`       | Provides button synchronization, debouncing and pulse generation.         |
| `hex_display.v`        | Drives the seven-segment display.                                         |

### B.4 FPGA Implementation Steps in Vivado

**Step 1 – Create the FPGA Project**

1. Open Xilinx Vivado 2024.2.

2. Create a new RTL project.

3. Select the Nexys A7 target device:

   `xc7a100tcsg324-1`

4. Select the appropriate project location.

**Step 2 – Add Core RTL Sources**

Add all six modules from the `rtl/` directory as Design Sources.

**Step 3 – Add FPGA Support Sources**

Add the following files as Design Sources:

- `nexys4_fifo_manual.v`
- `axi_simple_master.v`
- `button_pulse.v`
- `hex_display.v`

**Step 4 – Add the XDC Constraints**

1. Select Add Sources.
2. Choose Add or Create Constraints.
3. Add `nexys_a7.xdc`.
4. Verify that the pin assignments correspond to the Nexys A7 board.

The constraints file defines the FPGA pin assignments and clock constraints for the board interface.

**Step 5 – Set the FPGA Top Module**

Open the Design Sources hierarchy.

Select:

`nexys4_fifo_manual`

Right-click and select **Set as Top**.

This is the main difference between the simulation and FPGA implementation flows.

**Step 6 – Run Synthesis**

1. Open the Flow Navigator.
2. Select Run Synthesis.
3. Wait for synthesis to complete.
4. Open the synthesis report.
5. Check the resource utilization summary.

**Step 7 – Run Implementation**

1. Select Run Implementation.
2. Allow Vivado to complete placement and routing.
3. Open the timing summary.
4. Check setup and hold timing results.
5. Review any implementation warnings or errors.

**Step 8 – Generate the Bitstream**

1. Select Generate Bitstream.
2. Wait for bitstream generation to complete.
3. Verify that the process finishes successfully.

**Step 9 – Program the Nexys A7 Board**

1. Connect the Nexys A7 board to the computer using USB.
2. Power on the FPGA board.
3. Open Hardware Manager in Vivado.
4. Select Open Target.
5. Select Auto Connect.
6. Select Program Device.
7. Choose the generated `.bit` file.
8. Start programming.

**Step 10 – Perform Hardware Testing**

After programming, use the board switches and push buttons to perform FIFO operations.

Observe the corresponding values and status information through the LEDs and seven-segment display.

The hardware verification includes reset, register access, threshold configuration, FIFO data transfer, FIFO level monitoring, overflow and underflow conditions.

---

## 7. Top Module Summary

The project uses different top modules for different implementation purposes.

| Implementation  | Top Module                   | Purpose                                          |
| --------------- | ---------------------------- | ------------------------------------------------ |
| RTL Simulation  | `axi4_lite_sync_fifo_top_tb` | Testbench that verifies the complete RTL design. |
| Core RTL Design | `axi4_lite_sync_fifo_top`    | Integrates the AXI4-Lite FIFO peripheral.        |
| FPGA Hardware   | `nexys4_fifo_manual`         | Connects the peripheral to the Nexys A7 board.   |

**Important:** Do not set the testbench as the FPGA synthesis top module. The FPGA implementation must use `nexys4_fifo_manual` as its top module.

## 8. Register Map

| Address | Register       | Description                               |
| ------- | -------------- | ----------------------------------------- |
| `0x00`  | CONTROL        | FIFO control operations                   |
| `0x04`  | STATUS         | Full, empty, overflow and underflow flags |
| `0x08`  | FIFO LEVEL     | Current FIFO occupancy                    |
| `0x0C`  | THRESHOLD HIGH | Almost-full threshold                     |
| `0x10`  | THRESHOLD LOW  | Almost-empty threshold                    |
| `0x14`  | FIFO DATA      | FIFO data access                          |

## 9. Implementation Results

### FPGA Resource Utilization

| Resource        | Utilization |
| --------------- | ----------: |
| Slice LUTs      |         167 |
| Slice Registers |         490 |
| F7 Muxes        |          32 |
| Block RAM       |           0 |
| DSP             |           0 |
| Bonded I/O      |          85 |

### Timing Analysis

| Parameter                    |    Result |
| ---------------------------- | --------: |
| Worst Negative Slack (WNS)   | +5.201 ns |
| Worst Hold Slack (WHS)       | +0.106 ns |
| Failing Setup/Hold Endpoints |         0 |

### Power Analysis

The proposed RTL design was evaluated against an AXI Data FIFO IP reference design using Vivado power reports.

| Parameter           | Proposed Design | Industry Reference |
| ------------------- | --------------: | -----------------: |
| Total On-Chip Power |         0.096 W |            0.199 W |
| Dynamic Power       |         0.005 W |            0.108 W |
| Device Static Power |         0.091 W |            0.091 W |

**Reported power comparison:**

- Total power reduction: 51.76%
- Dynamic power reduction: 95.37%

*Note: These values are the results reported by Vivado for the respective implementations. Differences in implementation and switching-activity conditions should be considered when interpreting the comparison.*

## 10. Repository Structure

```text
AXI4-Lite-Low-Power-FIFO-Peripheral/
│
├── README.md
├── LICENSE
│
├── rtl/
│   ├── axi4_lite_sync_fifo_top.v
│   ├── axi4_lite_inter_reg_file.v
│   ├── ctrl_status_engine.v
│   ├── clock_gating.v
│   ├── power_gating.v
│   └── fifo_sync_core.v
│
├── simulation/
│   ├── testbench/
│   │   └── axi4_lite_sync_fifo_top_tb.v
│   ├── simulation_logs/
│   │   └── simulation_log.txt
│   └── waveforms/
│       └── waveform.png
│
├── fpga/
│   ├── nexys4_fifo_manual.v
│   ├── axi_simple_master.v
│   ├── button_pulse.v
│   ├── hex_display.v
│   └── constraints/
│       └── nexys_a7.xdc
│
├── reports/
│   ├── proposed_design/
│   │   ├── utilization_report.png
│   │   └── power_report.png
│   └── industry_design/
│       └── power_report.png
│
└── docs/
    ├── AXI4_Lite_FIFO_Project_Report.docx
    ├── AXI4_Lite_FIFO_Project_Presentation.pptx
    ├── project_architecture.png
    └── block_diagram.png
```

## 11. Project Documentation

Additional project documentation and implementation results are available in the `docs/` and `reports/` directories.

- Project Report
- Project Presentation
- System Architecture Diagram
- Functional Block Diagram
- FPGA Resource Utilization Report
- Power Analysis Reports
- Simulation Waveform

## 12. Project Team

**Team Members**

| Name                    | Student ID |
| ----------------------- | ---------- |
| Neeli Navya Jyothi      | R220164    |
| Thammineni Mallikarjuna | R220603    |
| Shaik Abdul Matheen     | R220080    |

**Project Guide**

K. Abdul Munaf
Assistant Professor
Department of Electronics and Communication Engineering

**Institution**

Rajiv Gandhi University of Knowledge Technologies (RGUKT), RK Valley
Department of Electronics and Communication Engineering

## 13. Tools and Technologies

- Verilog HDL
- Xilinx Vivado 2024.2
- Vivado XSim
- Nexys A7 FPGA Development Board
- AMBA AXI4-Lite Protocol
- Artix-7 FPGA Architecture

## 14. License

This project is distributed under the MIT License. Refer to the `LICENSE` file for details.

---

**Academic Project | Department of Electronics and Communication Engineering | RGUKT – RK Valley**
