## =============================================================================
##  fpga_top_nexys4.xdc
##  Constraints for: PMDC Motor Fault Detection — SVM Inference Demo
##  Board  : Digilent Nexys 4 (original, NOT Nexys 4 DDR)
##  FPGA   : Xilinx Artix-7  XC7A100T-1CSG324C
##  Tool   : Vivado 2015.x or later
##
##  All pin numbers verified against the official Digilent Nexys4_Master.xdc
##
##  fpga_top ports mapped:
##    clk   → E3   (100 MHz crystal oscillator, Bank 35 MRCC)
##    btnC  → E16  (centre button)
##    btnR  → R10  (right button)
##    btnL  → T16  (left button)
##    sw0   → U9   (slide switch SW0, used as reset)
##    led   → 16 LEDs  LD0–LD15
##    seg   → 7-segment cathodes CA–CG  (active low, common anode display)
##    an    → 4-bit anode enables AN0–AN3 (active low)
##             Note: Nexys 4 has 8 digits (AN0–AN7). We drive only AN0 (rightmost).
##             an[3:0] maps to AN0–AN3; AN4–AN7 are tied high (off) via the 4'b1111_0 logic
##             in fpga_top (assign an = 4'b1110 drives AN0 low, AN1–AN3 high).
##             For the Nexys 4's 8-digit display, update fpga_top to use [7:0] an
##             and assign an = 8'b1111_1110 if you want to be explicit — see note below.
## =============================================================================

## ── Clock ────────────────────────────────────────────────────────────────────
## Bank 35, IO_L12P_T1_MRCC_35, Sch = CLK100MHZ
set_property PACKAGE_PIN E3         [get_ports clk]
set_property IOSTANDARD  LVCMOS33   [get_ports clk]
create_clock -add -name sys_clk_pin -period 15.00 -waveform {0 5} [get_ports clk]

## ── Buttons ──────────────────────────────────────────────────────────────────
## btnC — centre button
## Bank 15, IO_L11N_T1_SRCC_15, Sch = BTNC
set_property PACKAGE_PIN E16        [get_ports btnC]
set_property IOSTANDARD  LVCMOS33   [get_ports btnC]

## btnR — right button  (next sample)
## Bank 14, IO_25_14, Sch = BTNR
set_property PACKAGE_PIN R10        [get_ports btnR]
set_property IOSTANDARD  LVCMOS33   [get_ports btnR]

## btnL — left button   (prev sample)
## Bank CONFIG, IO_L15N_T2_DQS_DOUT_CSO_B_14, Sch = BTNL
set_property PACKAGE_PIN T16        [get_ports btnL]
set_property IOSTANDARD  LVCMOS33   [get_ports btnL]

## ── Switch ───────────────────────────────────────────────────────────────────
## sw0 — SW0 slide switch (active-high reset: slide UP = reset)
## Bank 34, IO_L21P_T3_DQS_34, Sch = SW0
set_property PACKAGE_PIN U9         [get_ports sw0]
set_property IOSTANDARD  LVCMOS33   [get_ports sw0]

## ── LEDs ─────────────────────────────────────────────────────────────────────
## Bank 34 — all 16 user LEDs LD0–LD15
## LD0  IO_L24N_T3_34
set_property PACKAGE_PIN T8         [get_ports {led[0]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[0]}]
## LD1  IO_L21N_T3_DQS_34
set_property PACKAGE_PIN V9         [get_ports {led[1]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[1]}]
## LD2  IO_L24P_T3_34
set_property PACKAGE_PIN R8         [get_ports {led[2]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[2]}]
## LD3  IO_L23N_T3_34
set_property PACKAGE_PIN T6         [get_ports {led[3]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[3]}]
## LD4  IO_L12P_T1_MRCC_34
set_property PACKAGE_PIN T5         [get_ports {led[4]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[4]}]
## LD5  IO_L12N_T1_MRCC_34
set_property PACKAGE_PIN T4         [get_ports {led[5]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[5]}]
## LD6  IO_L22P_T3_34
set_property PACKAGE_PIN U7         [get_ports {led[6]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[6]}]
## LD7  IO_L22N_T3_34
set_property PACKAGE_PIN U6         [get_ports {led[7]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[7]}]
## LD8  IO_L10N_T1_34
set_property PACKAGE_PIN V4         [get_ports {led[8]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[8]}]
## LD9  IO_L8N_T1_34
set_property PACKAGE_PIN U3         [get_ports {led[9]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[9]}]
## LD10 IO_L7N_T1_34
set_property PACKAGE_PIN V1         [get_ports {led[10]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[10]}]
## LD11 IO_L17P_T2_34
set_property PACKAGE_PIN R1         [get_ports {led[11]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[11]}]
## LD12 IO_L13N_T2_MRCC_34
set_property PACKAGE_PIN P5         [get_ports {led[12]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[12]}]
## LD13 IO_L7P_T1_34
set_property PACKAGE_PIN U1         [get_ports {led[13]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[13]}]
## LD14 IO_L15N_T2_DQS_34
set_property PACKAGE_PIN R2         [get_ports {led[14]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[14]}]
## LD15 IO_L15P_T2_DQS_34
set_property PACKAGE_PIN P2         [get_ports {led[15]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {led[15]}]

## ── 7-Segment Display — Cathodes (active low) ────────────────────────────────
## seg[0] = CA (segment a)   IO_L2N_T0_34
set_property PACKAGE_PIN L3         [get_ports {seg[0]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[0]}]
## seg[1] = CB (segment b)   IO_L3N_T0_DQS_34
set_property PACKAGE_PIN N1         [get_ports {seg[1]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[1]}]
## seg[2] = CC (segment c)   IO_L6N_T0_VREF_34
set_property PACKAGE_PIN L5         [get_ports {seg[2]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[2]}]
## seg[3] = CD (segment d)   IO_L5N_T0_34
set_property PACKAGE_PIN L4         [get_ports {seg[3]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[3]}]
## seg[4] = CE (segment e)   IO_L2P_T0_34
set_property PACKAGE_PIN K3         [get_ports {seg[4]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[4]}]
## seg[5] = CF (segment f)   IO_L4N_T0_34
set_property PACKAGE_PIN M2         [get_ports {seg[5]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[5]}]
## seg[6] = CG (segment g)   IO_L6P_T0_34
set_property PACKAGE_PIN L6         [get_ports {seg[6]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {seg[6]}]

## ── 7-Segment Display — Anodes (active low) ──────────────────────────────────
## fpga_top drives: assign an = 4'b1110  (AN0 active, AN1–AN3 off)
## an[0] = AN0  rightmost digit  IO_L18N_T2_34
set_property PACKAGE_PIN N6         [get_ports {an[0]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {an[0]}]
## an[1] = AN1                   IO_L18P_T2_34
set_property PACKAGE_PIN M6         [get_ports {an[1]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {an[1]}]
## an[2] = AN2                   IO_L4P_T0_34
set_property PACKAGE_PIN M3         [get_ports {an[2]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {an[2]}]
## an[3] = AN3                   IO_L13_T2_MRCC_34
set_property PACKAGE_PIN N5         [get_ports {an[3]}]
set_property IOSTANDARD  LVCMOS33   [get_ports {an[3]}]

## ── Timing constraints ───────────────────────────────────────────────────────
## All button/switch inputs are asynchronous — set false path to avoid
## timing errors across the debounce synchroniser FFs
set_false_path -from [get_ports btnC]
set_false_path -from [get_ports btnR]
set_false_path -from [get_ports btnL]
set_false_path -from [get_ports sw0]
