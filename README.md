# AXI Back-to-Back Verification Environment

A comprehensive AXI protocol verification implemented in SystemVerilog. This back-to-back Verification Environment contains both **master BFM (Bus Functional Model)** and **slave BFM** for AXI protocol verification on both interfaces.


---

## Overview

This environment implements:
- a randomized **transaction generator** (GEN)  
- a **driver BFM** (BFM) that drives the AXI interface  
- a **monitor** (MON) that reconstructs transactions from pin activity  
- a **slave BFM** memory model for read/write behavior  

It includes assertions to validate AXI channel timing and stability

---

## Files 

- `axi_interface.sv`  
- `axi_transaction.sv`  
- `axi_gen.sv`  
- `axi_bfm.sv`  
- `axi_slave_bfm.sv`  
- `axi_mon.sv`  
- `axi_coverage.sv`  
- `axi_env.sv`  
- `axi_test.sv`  
- `axi_config_db.sv`  
- `axi_tb_top.sv`  
- `top.svh`  
- `run.do` 

---

## How to run

- clone the repo
- change the file path to your path
- run the code in questasim using do run.do command

## Testbench architecture
![r_tb](https://github.com/user-attachments/assets/5420cfb5-1437-4928-9397-c41acb20b16b)

### Write Waveform
![write](https://github.com/user-attachments/assets/d6b47d00-e37a-44b1-88c4-af7ab71ab387)

### Read Waveform
![read](https://github.com/user-attachments/assets/001554b4-7c11-44d2-b89e-ed577fa4cdee)

### Detailed file descriptions
- **`axi_interface.sv`** — AXI interface definition with clocking blocks, driver/monitor modports, and protocol assertions (stability, wlast/rlast timing, data-after-address checks).  
- **`axi_transaction.sv`** — Transaction class used by generator, BFM and monitor; contains constraints for awlen/awsize/arlen/arsize and wdata sizing.  
- **`axi_gen.sv`** — Randomized generator that creates `write`, `read`, and `write_read` transactions and posts them to `axi_config_db::gen2bfm`. Increase the repeat count here to exercise more scenarios.  
- **`axi_bfm.sv`** — Master BFM (driver) that consumes transactions from the mailbox and toggles the interface via `driver_cb` clocking. Handles AW/W/AR/R/B handshakes.  
- **`axi_slave_bfm.sv`** — Slave BFM memory model: byte-addressable memory, write-strobe handling, read assembly by `arsize`. Used to respond to master reads and to store write data.  
- **`axi_mon.sv`** — Monitor that samples pin-level handshakes from `monitor_cb`, reconstructs transactions and posts them to `axi_config_db::mon2cov` for coverage.  
- **`axi_coverage.sv`** — Covergroup sampling AW attributes (AWLEN, AWSIZE, AWBURST). Manual sampling task `sample_from_tx` is invoked by the coverage runner.  
- **`axi_env.sv`** — Environment that instantiates generator, BFM, monitor, slave BFM and coverage and runs them in parallel (fork/join).  
- **`axi_test.sv`** — Top-level program that creates and runs the environment.  
- **`axi_config_db.sv`** — Static handles and mailboxes used to connect components (`cb_intf`, `gen2bfm`, `mon2cov`, `mon2cov`).  
- **`axi_tb_top.sv`** — Testbench top module: clock/reset generation, interface instantiation and assignment `axi_config_db::cb_intf = intf;`.  
- **`top.svh`** — Include list for compilation order.  
- **`run.do`** — Questa/ModelSim run script (edit file paths as needed).





