# design_project_1
# FPGA-Based SPI Master

## Project Overview

Designed and implemented a 16-bit Serial Peripheral Interface (SPI) master using Verilog HDL in Xilinx Vivado.

The design operates in SPI Mode 3 and supports full-duplex communication, configurable clock division, and automatic chip select control. A finite state machine coordinates the transmission and reception of data.

All five design modules were successfully verified through behavioral simulation.

## Hardware and Software

- Xilinx Vivado 2023.1
- Verilog HDL
- Zybo Z7-10 target device
- Xilinx Simulator (XSim)
- SPI communication protocol

## Technical Specifications

| Parameter | Specification |
|-----------|---------------|
| SPI Mode | Mode 3 |
| CPOL | 1 |
| CPHA | 1 |
| System Clock | 50 MHz |
| Data Width | 16 bits |
| Clock Divider | Configurable, 8-bit |
| Tested SPI Frequency | 8.33 MHz |
| Communication | Full-duplex |
| Bit Order | MSB first |
| Chip Select | Active-low |
| FSM States | IDLE, TRANSFER, DONE |

## System Architecture

The SPI master consists of four interconnected submodules.

### Clock Divider

Generates alternating falling-edge and rising-edge enable pulses based on a configurable clock divider.

### Shift Register

Handles 16-bit serial data transmission through MOSI and data reception through MISO.

### Chip Select Controller

Controls the active-low chip select signal during SPI communication.

### Finite State Machine

Coordinates data transfers, clock generation, chip select control, bit counting, and transfer completion.

### SPI Master

Integrates all four submodules into a complete SPI communication system.

## Simulation Results

| Module | Result |
|--------|--------|
| SPI Clock Divider | Passed |
| SPI Shift Register | Passed |
| SPI Chip Select Controller | Passed |
| SPI FSM Controller | Passed |
| SPI Master Integration | Passed |

## Final SPI Master Verification

| Parameter | Result |
|-----------|--------|
| Transmitted Data | 0xA5C3 |
| Received Data | 0x1940 |
| Extracted ADC Value | 202 |
| Completed Transfers | 3 |
| Start While Busy | Ignored |
| Start While Disabled | Ignored |
| Final Testbench Errors | 0 |
| Simulation Duration | 6.7 us |

The final simulation successfully demonstrated 16-bit full-duplex SPI communication, consecutive data transfers, and correct transfer completion.

## Repository Structure

    FPGA-SPI-Master/
    ├── rtl/
    │   ├── spi_clk_div.v
    │   ├── spi_shift_reg.v
    │   ├── spi_cs_ctrl.v
    │   ├── spi_fsm.v
    │   └── spi_master.v
    ├── testbench/
    │   ├── tb_spi_clk_div.v
    │   ├── tb_spi_shift_reg.v
    │   ├── tb_spi_cs_ctrl.v
    │   ├── tb_spi_fsm.v
    │   └── tb_spi_master.v
    ├── images/
    └── README.md

## Skills Demonstrated

- FPGA and digital logic design
- Verilog HDL programming
- SPI communication
- Finite state machine design
- Clock division and timing control
- Serial data transmission and reception
- Modular RTL design
- Testbench development
- Behavioral simulation and verification

## Academic Project

ECE 520/L - System-on-Chip Design

Design Project Part 1: SPI Master

## Simulation Waveforms

### SPI Clock Divider

![Clock Divider](images/spi_clk_div_waveform.png)

### SPI Shift Register

![Shift Register](images/spi_shift_reg_waveform.png)

### SPI Chip Select Controller

![Chip Select Controller](images/spi_cs_ctrl_waveform.png)

### SPI Finite State Machine

![FSM Controller](images/spi_fsm_waveform.png)

### Complete SPI Master Simulation

![SPI Master](images/spi_master_waveform.png)

### Final Verification Results

![Simulation Results](images/spi_master_results.png)
