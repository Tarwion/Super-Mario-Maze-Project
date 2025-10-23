################################################################################
# CS220: Digital Circuits Lab
# Computer Science Department
# University of Crete
#
# Date: 2025/03/10
# Author: CS220 Instructors
# Filename: lab3.xdc
# Description: [BASYS 3] Xilinx Design Constraint file for Lab 3
#
################################################################################

create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} -add [get_ports sys_clk]
set_clock_groups -logically_exclusive -group [get_clocks -include_generated_clocks clk_out1_clk_wiz_0] -group [get_clocks -include_generated_clocks clk_out2_clk_wiz_0]

# clk setup
set_property -dict {PACKAGE_PIN W5  IOSTANDARD LVCMOS33} [get_ports sys_clk]
# rst setup - dip first from left
set_property -dict {PACKAGE_PIN R2  IOSTANDARD LVCMOS33} [get_ports rst]

# ----------------------------------------------------------------------------
# Switches
# ----------------------------------------------------------------------------

# switch for enable - second from left
set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports i_enable]
# switch for mode - third from left
set_property -dict {PACKAGE_PIN U1 IOSTANDARD LVCMOS33} [get_ports i_mode]

# switches from locations - starting at first from right
#set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports {i_dip[0]}]
#set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports {i_dip[1]}]
#set_property -dict {PACKAGE_PIN W16 IOSTANDARD LVCMOS33} [get_ports {i_dip[2]}]
#set_property -dict {PACKAGE_PIN W17 IOSTANDARD LVCMOS33} [get_ports {i_dip[3]}]
#set_property -dict {PACKAGE_PIN W15 IOSTANDARD LVCMOS33} [get_ports {i_dip[4]}]
#set_property -dict {PACKAGE_PIN V15 IOSTANDARD LVCMOS33} [get_ports {i_dip[5]}]
#set_property -dict {PACKAGE_PIN W14 IOSTANDARD LVCMOS33} [get_ports {i_dip[6]}]
#set_property -dict {PACKAGE_PIN W13 IOSTANDARD LVCMOS33} [get_ports {i_dip[7]}]
#set_property -dict {PACKAGE_PIN V2  IOSTANDARD LVCMOS33} [get_ports {i_dip[8]}]
#set_property -dict {PACKAGE_PIN T3  IOSTANDARD LVCMOS33} [get_ports {i_dip[9]}]
#set_property -dict {PACKAGE_PIN T2  IOSTANDARD LVCMOS33} [get_ports {i_dip[10]}]
#set_property -dict {PACKAGE_PIN R3  IOSTANDARD LVCMOS33} [get_ports {i_dip[11]}]

# ----------------------------------------------------------------------------
# User Push Buttons
# ----------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports i_control]
set_property -dict {PACKAGE_PIN T18 IOSTANDARD LVCMOS33} [get_ports i_up]
set_property -dict {PACKAGE_PIN U17 IOSTANDARD LVCMOS33} [get_ports i_down]
set_property -dict {PACKAGE_PIN W19 IOSTANDARD LVCMOS33} [get_ports i_left]
set_property -dict {PACKAGE_PIN T17 IOSTANDARD LVCMOS33} [get_ports i_right]

# ----------------------------------------------------------------------------
# Seven Segment Display
# ----------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN W7 IOSTANDARD LVCMOS33} [get_ports {o_seg[0]}]
set_property -dict {PACKAGE_PIN W6 IOSTANDARD LVCMOS33} [get_ports {o_seg[1]}]
set_property -dict {PACKAGE_PIN U8 IOSTANDARD LVCMOS33} [get_ports {o_seg[2]}]
set_property -dict {PACKAGE_PIN V8 IOSTANDARD LVCMOS33} [get_ports {o_seg[3]}]
set_property -dict {PACKAGE_PIN U5 IOSTANDARD LVCMOS33} [get_ports {o_seg[4]}]
set_property -dict {PACKAGE_PIN V5 IOSTANDARD LVCMOS33} [get_ports {o_seg[5]}]
set_property -dict {PACKAGE_PIN U7 IOSTANDARD LVCMOS33} [get_ports {o_seg[6]}]
#dp
set_property -dict {PACKAGE_PIN V7 IOSTANDARD LVCMOS33} [get_ports {o_seg[7]}]

set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {o_seg_en[0]}]
set_property -dict {PACKAGE_PIN U4 IOSTANDARD LVCMOS33} [get_ports {o_seg_en[1]}]
set_property -dict {PACKAGE_PIN V4 IOSTANDARD LVCMOS33} [get_ports {o_seg_en[2]}]
set_property -dict {PACKAGE_PIN W4 IOSTANDARD LVCMOS33} [get_ports {o_seg_en[3]}]


# ----------------------------------------------------------------------------
# Leds
# ----------------------------------------------------------------------------

set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports {o_leds[0]}]
set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports {o_leds[1]}]
set_property -dict {PACKAGE_PIN U19 IOSTANDARD LVCMOS33} [get_ports {o_leds[2]}]
set_property -dict {PACKAGE_PIN V19 IOSTANDARD LVCMOS33} [get_ports {o_leds[3]}]
set_property -dict {PACKAGE_PIN W18 IOSTANDARD LVCMOS33} [get_ports {o_leds[4]}]
set_property -dict {PACKAGE_PIN U15 IOSTANDARD LVCMOS33} [get_ports {o_leds[5]}]
set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33} [get_ports {o_leds[6]}]
set_property -dict {PACKAGE_PIN V14 IOSTANDARD LVCMOS33} [get_ports {o_leds[7]}]
set_property -dict {PACKAGE_PIN V13 IOSTANDARD LVCMOS33} [get_ports {o_leds[8]}]
set_property -dict {PACKAGE_PIN V3  IOSTANDARD LVCMOS33} [get_ports {o_leds[9]}]
set_property -dict {PACKAGE_PIN W3  IOSTANDARD LVCMOS33} [get_ports {o_leds[10]}]
set_property -dict {PACKAGE_PIN U3  IOSTANDARD LVCMOS33} [get_ports {o_leds[11]}]
set_property -dict {PACKAGE_PIN P3  IOSTANDARD LVCMOS33} [get_ports {o_leds[12]}]
set_property -dict {PACKAGE_PIN N3  IOSTANDARD LVCMOS33} [get_ports {o_leds[13]}]
set_property -dict {PACKAGE_PIN P1  IOSTANDARD LVCMOS33} [get_ports {o_leds[14]}]
set_property -dict {PACKAGE_PIN L1  IOSTANDARD LVCMOS33} [get_ports {o_leds[15]}]

# ----------------------------------------------------------------------------
# VGA outputs
# ----------------------------------------------------------------------------
set_property -dict {PACKAGE_PIN P19 IOSTANDARD LVCMOS33} [get_ports o_hsync]
set_property -dict {PACKAGE_PIN R19 IOSTANDARD LVCMOS33} [get_ports o_vsync]

# red[3]
set_property -dict {PACKAGE_PIN N19 IOSTANDARD LVCMOS33} [get_ports {o_rgb[11]}]
# red[2]
set_property -dict {PACKAGE_PIN J19 IOSTANDARD LVCMOS33} [get_ports {o_rgb[10]}]
# red[1]
set_property -dict {PACKAGE_PIN H19 IOSTANDARD LVCMOS33} [get_ports {o_rgb[9]}]
# red[0]
set_property -dict {PACKAGE_PIN G19 IOSTANDARD LVCMOS33} [get_ports {o_rgb[8]}]
# green[3]
set_property -dict {PACKAGE_PIN D17 IOSTANDARD LVCMOS33} [get_ports {o_rgb[7]}]
# green[2]
set_property -dict {PACKAGE_PIN G17 IOSTANDARD LVCMOS33} [get_ports {o_rgb[6]}]
# green[1]
set_property -dict {PACKAGE_PIN H17 IOSTANDARD LVCMOS33} [get_ports {o_rgb[5]}]
# green[0]
set_property -dict {PACKAGE_PIN J17 IOSTANDARD LVCMOS33} [get_ports {o_rgb[4]}]
# blue[3]
set_property -dict {PACKAGE_PIN J18 IOSTANDARD LVCMOS33} [get_ports {o_rgb[3]}]
# blue[2]
set_property -dict {PACKAGE_PIN K18 IOSTANDARD LVCMOS33} [get_ports {o_rgb[2]}]
# blue[1]
set_property -dict {PACKAGE_PIN L18 IOSTANDARD LVCMOS33} [get_ports {o_rgb[1]}]
# blue[0]
set_property -dict {PACKAGE_PIN N18 IOSTANDARD LVCMOS33} [get_ports {o_rgb[0]}]


