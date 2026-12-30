
################################################
## CLOCK - 100 MHz
## Clock sys_clock da duoc khai bao boi Clock Wizard
################################################

set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports {sys_clock}]


################################################
## RESET - CK_RST (Active Low)
################################################

set_property -dict { PACKAGE_PIN C2 IOSTANDARD LVCMOS33 } [get_ports {reset}]


################################################
## RGB LED 0 - LD0
################################################

set_property -dict { PACKAGE_PIN G6 IOSTANDARD LVCMOS33 } [get_ports {led0_r_pwm}]
set_property -dict { PACKAGE_PIN F6 IOSTANDARD LVCMOS33 } [get_ports {led0_g_pwm}]
set_property -dict { PACKAGE_PIN E1 IOSTANDARD LVCMOS33 } [get_ports {led0_b_pwm}]


################################################
## RGB LED 1 - LD1
################################################

set_property -dict { PACKAGE_PIN G3 IOSTANDARD LVCMOS33 } [get_ports {led1_r_pwm}]
set_property -dict { PACKAGE_PIN J4 IOSTANDARD LVCMOS33 } [get_ports {led1_g_pwm}]
set_property -dict { PACKAGE_PIN G4 IOSTANDARD LVCMOS33 } [get_ports {led1_b_pwm}]


################################################
## USB UART
################################################

## FPGA UART RX
set_property -dict { PACKAGE_PIN A9 IOSTANDARD LVCMOS33 } [get_ports {usb_uart_rxd}]

## FPGA UART TX
set_property -dict { PACKAGE_PIN D10 IOSTANDARD LVCMOS33 } [get_ports {usb_uart_txd}]


################################################
## FPGA CONFIGURATION VOLTAGE - ARTY A7-35T
################################################

set_property CFGBVS VCCO [current_design]

set_property CONFIG_VOLTAGE 3.3 [current_design]
