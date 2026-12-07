# Design and Physical Implementation of a Round-Robin Bus Arbiter

A parameterizable, mask-based round-robin bus arbiter implemented in Verilog HDL. The project demonstrates the digital design flow from RTL coding and simulation through FPGA synthesis and standard-cell physical implementation using the SkyWater SKY130 HD platform.

## Project overview

In a system-on-chip (SoC), multiple bus masters may request access to one shared resource. A fixed-priority arbiter can repeatedly favour the same requester, causing lower-priority masters to wait indefinitely.

This project implements a **round-robin arbiter** for `N` requesters. It grants access to one active requester at a time and rotates priority after each grant. The default configuration is four masters (`N = 4`).

The implementation uses a thermometer-coded priority mask, a masked priority encoder, an unmasked priority encoder for wrap-around, and a grant-selection multiplexer.

## Features

- Parameterizable number of bus masters (`N`).
- One-hot grant output: at most one master is selected.
- Combinational request-to-grant decision in the same cycle.
- Rotating priority to avoid fixed-priority starvation.
- Wrap-around when no active request is selected by the current mask.
- Asynchronous active-low reset.
- Directed Verilog testbench for rotation, late joining, idle recovery, and isolated requests.

## Repository structure

```text
round-robin-bus-arbiter/
├── README.md
├── rr_arbiter.v
└── tb_rr_arbiter.v
```

## Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 | System clock |
| `rst_n` | Input | 1 | Active-low asynchronous reset |
| `req` | Input | N | Request vector; bit `k` indicates master `k` is requesting |
| `grant` | Output | N | One-hot grant vector; zero when there are no requests |

The default parameter is `N = 4`.

## How the arbitration works

1. **Reset:** The mask is initialized to all ones, giving master 0 the initial highest priority.
2. **Mask requests:** `masked_req = req & mask` filters requests according to the current priority position.
3. **Select a winner:** The expression `x & ~(x - 1)` isolates the lowest set bit of a non-zero vector. The arbiter applies it to both the masked and unmasked request vectors.
4. **Wrap around:** If `masked_req` is non-zero, its selected bit becomes the grant. Otherwise, the unmasked selection is used.
5. **Rotate priority:** `next_mask = ~(grant | (grant - 1))` updates the mask so that priority moves to masters above the most recently granted master.
6. **Hold during idle:** When `req` is zero, the mask retains its previous value and `grant` is zero.

## Example behaviour

For the four-master configuration:

| Scenario | Request (`req`) | Expected grant behaviour |
|---|---|---|
| Masters 0, 1 and 2 request | `0111` | `0001`, `0010`, `0100`, then wrap to `0001` |
| All four masters request | `1111` | Rotation continues, including `1000` |
| No master requests | `0000` | `0000` |
| Only master 3 requests | `1000` | `1000` |

The grant is combinational, while the priority mask changes on the rising clock edge.

## Tools used

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL design and testbench |
| Xilinx Vivado / ISE | Simulation, elaboration, synthesis and FPGA implementation |
| WSL 2, Ubuntu and Docker | Linux environment for the physical-design flow |
| OpenROAD-flow-scripts | Automated RTL-to-GDSII flow |
| Yosys | Logic synthesis |
| OpenROAD | Floorplanning, placement, clock-tree synthesis and routing |
| SKY130 HD PDK | Open-source standard-cell library and process design rules |
| KLayout | Viewing the final GDSII layout |

## Running the simulation

### Using Vivado

1. Create a new RTL project.
2. Add `rr_arbiter.v` and `tb_rr_arbiter.v` as design sources.
3. Set `tb_rr_arbiter` as the simulation top module.
4. Run behavioural simulation.
5. Inspect `clk`, `rst_n`, `req`, and `grant` in the waveform window.

### Using Icarus Verilog

If Icarus Verilog is installed, run:

```bash
iverilog -g2012 -o arbiter_sim rr_arbiter.v tb_rr_arbiter.v
vvp arbiter_sim
```

The testbench prints the time, reset, request, and grant values to the console.

## FPGA and physical implementation

The project report records FPGA synthesis/implementation using Xilinx tools and a separate open-source physical-design run targeting the `sky130hd` platform.

The OpenROAD-flow-scripts run used a design configuration and timing constraints (SDC) in addition to the RTL. Those run-specific configuration files are not included in this repository because they were not reproduced in the submitted report's appendix. Add the actual `config.mk`, SDC, and any platform-specific files from the original project workspace before claiming that this repository alone reproduces the complete physical-design run.

The report records the following physical-design stages:

1. Floorplanning
2. Global placement
3. Clock-tree synthesis
4. Routing
5. Final database generation
6. GDSII generation and inspection in KLayout

The reported final GDSII file was named `6_final.gds`, with the OpenROAD top cell named `busarbiter`.

## Reported results

The project report records these results:

- Directed simulation showed round-robin rotation for the tested request patterns.
- The elaborated RTL schematic was reported as containing 15 cells, 10 I/O ports, and 50 nets.
- The Xilinx ISE synthesis estimate for a Spartan-3E target reported 17 four-input LUTs and 4 flip-flops.
- The reported minimum clock period for that synthesis estimate was approximately 6.991 ns (143.041 MHz).
- The OpenROAD flow completed through final GDSII generation on SKY130 HD.

**Interpretation note:** These figures come from different tools and implementation targets. The Spartan-3E synthesis timing estimate is not a post-route timing sign-off result for the SKY130 layout. The report also references an Artix-7 device view in its FPGA implementation discussion; do not treat the Spartan-3E estimate and Artix-7 implementation as the same target.

## Current limitations

- The included testbench is directed and relies on waveform/console inspection; it does not contain a self-checking scoreboard.
- No formal proof of fairness is included.
- Only the four-master (`N = 4`) configuration is covered by the reported simulation and implementation.
- The grant output is combinational and is not registered.
- There is no burst-locking, weighted arbitration, or priority-class feature.
- The repository contains the RTL and testbench, but not the full OpenROAD configuration, SDC, generated databases, or GDSII output.

## Future enhancements

- Add a self-checking testbench with a reference model and randomized request patterns.
- Add assertions or formal verification for one-hot grant and fairness properties.
- Test multiple values of `N` and compare area, timing, and power.
- Add registered grant output if required by the surrounding system timing.
- Explore burst locking, weighted arbitration, or priority classes.
- Include the exact OpenROAD configuration, SDC, reports, and final GDSII as project artifacts.

## Contributors

- Hamsanand
- Vaibhav
- Sri Balaji

## Academic details

- **Institution:** SRM Institute of Science and Technology
- **Department:** Electronics and Communication Engineering
- **Course:** 21ECC311L – VLSI Design Laboratory
- **Semester:** V, 2026–2027

---

This repository is based on the team's mini-project report, **Design and Physical Implementation of a Round-Robin Bus Arbiter** (submitted 11 November 2026).
