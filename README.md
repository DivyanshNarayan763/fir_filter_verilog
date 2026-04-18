# FIR Filter in Verilog

## Overview

This project implements a configurable FIR (Finite Impulse Response) filter using Verilog HDL.
The design supports multiple filtering modes and follows a complete VLSI flow including simulation, synthesis, and physical design.

## Features

* FIR filter implementation in Verilog
* Supports multiple modes:

  * Low Pass Filter (LPF)
  * High Pass Filter (HPF)
  * Band Pass Filter (BPF)
* Testbench for functional verification
* Synthesis using Cadence Genus
* Physical design using Cadence Innovus

## Filter Modes

The filter operates in three selectable modes:

* **LPF**: Passes low-frequency components and attenuates high frequencies
* **HPF**: Passes high-frequency components and attenuates low frequencies
* **BPF**: Passes a specific frequency band while rejecting others

## Project Structure

* `src/` : RTL design files and constraints (.v, .sdc)
* `tb/` : Testbench files
* `docs/` : Simulation, synthesis, and layout results

## Simulation Results

![Waveform](docs/simulation/top_module_simul.png)

## Synthesis & Layout

* Timing and area reports included
* Synthesis generated using Cadence Genus
* Layout generated using Cadence Innovus

## Tools Used

* Verilog HDL
* Cadence Genus
* Cadence Innovus

## Future Improvements

* Validate filter frequency response using MATLAB to obtain magnitude and phase characteristics
* Compare theoretical and implemented filter responses for LPF, HPF, and BPF modes
* Integrate coefficient generation and analysis workflow between MATLAB and Verilog design
* Improve verification by including frequency-domain analysis in addition to time-domain simulation
* Parameterizable filter coefficients
* Optimization for timing and power