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

![Waveform](docs/simulation/fir_waveform_output.png)

## Synthesis & Layout

* Timing and area reports included
* Layout generated using Cadence Innovus

## Tools Used

* Verilog HDL
* Cadence Genus
* Cadence Innovus

## Future Improvements

* Parameterizable filter coefficients
* Optimization for timing and power
