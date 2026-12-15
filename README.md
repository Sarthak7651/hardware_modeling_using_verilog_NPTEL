# Hardware Modeling using Verilog (NPTEL)

Verilog designs and testbenches I wrote while following the NPTEL course **Hardware Modeling using Verilog** by Prof. Indranil Sengupta, IIT Kharagpur. The repository covers the course from basic gate-level modeling through sequential design, testbenches, pipelining and a simple processor.

## About the course

- **Course:** Hardware Modeling using Verilog (NPTEL / SWAYAM)
- **Instructor:** Prof. Indranil Sengupta, IIT Kharagpur
- **Duration:** 8 weeks
- **Focus:** Writing synthesizable Verilog, modeling combinational and sequential circuits, writing testbenches, and completing small case studies

## Topics covered

| Week | Topic |
|------|-------|
| 1 | Introduction to the digital circuit design flow |
| 2 | Verilog variables, operators and language constructs |
| 3 | Modeling combinational circuits |
| 4 | Modeling sequential circuits |
| 5 | Testbenches and design simulation |
| 6 | Behavioral versus structural modeling |
| 7 | Pipelining, memory and other modeling issues |
| 8 | Processor design using Verilog |

## Repository structure

```
.
├── week1_.../
├── week2_.../
├── ...
└── README.md
```

> Update the tree above to match your actual folder names.

Each design normally has two files:

- `<design>.v`: the RTL module
- `<design>_tb.v`: the testbench that drives and checks it

## Tools

- **Simulator:** Xilinx Vivado (XSim) *(change this to the tool you actually used, for example Icarus Verilog or ModelSim)*
- **Waveform viewer:** Vivado waveform window *(or GTKWave)*

## How to run

### Using Icarus Verilog and GTKWave

```bash
iverilog -o sim <design>.v <design>_tb.v
vvp sim
gtkwave dump.vcd
```

### Using Vivado

1. Create a new RTL project.
2. Add `<design>.v` as a design source and `<design>_tb.v` as a simulation source.
3. Set the testbench as the top simulation module.
4. Run behavioral simulation and inspect the waveforms.

## What I learned

- Writing synthesizable combinational and sequential logic, including FSMs
- Correct use of blocking and non-blocking assignments
- Structural and behavioral modeling styles and when to use each
- Writing self-checking testbenches and reading waveforms
- Pipelining and memory modeling
- Putting the pieces together in a small processor design

## Author

**Sarthak**
GitHub: [@Sarthak7651](https://github.com/Sarthak7651)

## Acknowledgements

- Prof. Indranil Sengupta, IIT Kharagpur, and the NPTEL team for the course material
