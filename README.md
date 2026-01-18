# Trigonometry and Polynomial Graphing Calculator (Basys3 + Raspberry Pi)

## Overview

This project implements a **trigonometry and polynomial graphing calculator** on the **Basys3 FPGA**, extended with **UART communication to a Raspberry Pi (RPi)** for enhanced input flexibility. The system is written fully in **Verilog** and uses **Q16.16 fixed-point arithmetic** to achieve high numerical precision.

Core supported features include:

- Trigonometric computation
- Real-time graphical plotting
- Polynomial expression plotting
- UART-based interaction between FPGA and Raspberry Pi

## Hardware & Tools

- **FPGA Board**: Digilent Basys3 (Artix-7)
- **SOC Controller**: Raspberry Pi (UART) connected to JC
- **Display**: Dual 96x64 OLEDs (JA – Left OLED, JB – Right OLED)
- **EDA Tool**: Xilinx Vivado **2018.2**
- **Arithmetic Format**: Q16.16 fixed-point

## Features

### 1. UART Communication

- UART link between **Raspberry Pi** and **Basys3**
- Enables external input injection
- UART runs independently from button-based input

### 2. Trigonometric Calculator

- Supported functions: `sin(x)`, `cos(x)`, `atan(x), atan2(x)`
- Computation method:
  - Taylor series approximation
  - Horner’s method for efficient polynomial evaluation
  - Quadrant-based range reduction
- Accuracy:
  - Error ≈ `1e-4` for `sin` and `cos`
  - Error ≈ `1e-4` for `atan(x < 0.9)`

All computations are performed in **Q16.16 fixed-point**, with internal conversion to **Q8.24** where higher precision is required.

### 3. Graphics & Display System

The display system is split into two regions:

- **Left OLED**: Menu navigation and input
- **Right OLED**: Graphical output and plotting

#### Graphic Mode

- Fixed plots: `sin(x)`, `cos(x)`, `atan(x)`
- Dynamic plots: **Polynomial expressions**
- Features:
  - Zoom in/out (rngx, rngy)
  - Shift left/right/up/down
  - Reset view to center

Graphs are rendered directly on the OLED in real time.

## Controls (FPGA Input)

### Navigation (Left OLED)

- **BTNU / BTND**: Move up / down
- **BTNL / BTNR**: Move left / right
- **BTNC**: Select and/or confirm
- **BTNR (Long Press)**: Transfer control to right OLED (graphics mode)

### Graphics Control (Right OLED)

- **BTNU / BTND / BTNL / BTNR**: Pan graph
- **BTNC**: Reset graph to center
- **BTNL (Long Press)**: Transfer control to left OLED (graphics mode)

For controls using UART, please review the instruction when `/RPi/main.py` is run. 

## Project Setup Instructions

### Requirements

- Xilinx Vivado **2018.2**
- Basys3 board connected via USB
- Raspberry Pi connected via UART (optional but recommended), following the wiring diagram below:

  ![Wiring diagram](./images/wiring_diagram.png)

### Steps

1. Open **Vivado 2018.2**
2. Click **Open Project**
3. Select the provided `.xpr` file
4. Generate Bitstream
5. Program the Basys3 board
6. (Optional) Connect Raspberry Pi via UART
7. (Optional) Copy and run `/RPi/main.py` in the RPi
