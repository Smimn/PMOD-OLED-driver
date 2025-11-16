## FPGA Configuration I/O Options
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

## SPI Configuration (Standard SPI Mode)
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 1 [current_design]
set_property CONFIG_MODE SPIx1 [current_design]

## Clock (12 MHz input)
set_property -dict { PACKAGE_PIN F14   IOSTANDARD LVCMOS33 } [get_ports { CLK_12MHz }];
create_clock -add -name sys_clk_pin -period 83.333 -waveform {0 41.667} [get_ports { CLK_12MHz }];

## LED (No changes as per request)
set_property -dict { PACKAGE_PIN E18   IOSTANDARD LVCMOS33 } [get_ports { LED2 }];
set_property -dict { PACKAGE_PIN F13   IOSTANDARD LVCMOS33 } [get_ports { LED3 }];
set_property -dict { PACKAGE_PIN E13   IOSTANDARD LVCMOS33 } [get_ports { LED4 }];
set_property -dict { PACKAGE_PIN H15   IOSTANDARD LVCMOS33 } [get_ports { LED5 }];

## Button Inputs
set_property -dict { PACKAGE_PIN G15   IOSTANDARD LVCMOS33 } [get_ports { BTN0 }];
set_property -dict { PACKAGE_PIN K16   IOSTANDARD LVCMOS33 } [get_ports { BTN1 }];
set_property -dict { PACKAGE_PIN J16   IOSTANDARD LVCMOS33 } [get_ports { BTN2 }];
set_property -dict { PACKAGE_PIN H13   IOSTANDARD LVCMOS33 } [get_ports { BTN3 }];
#rgb leds
set_property -dict { PACKAGE_PIN J15   IOSTANDARD LVCMOS33 } [get_ports { RED_0 }];
set_property -dict { PACKAGE_PIN F15   IOSTANDARD LVCMOS33 } [get_ports { BLUE_0 }];
set_property -dict { PACKAGE_PIN G17   IOSTANDARD LVCMOS33 } [get_ports { GREEN_0 }];

set_property -dict { PACKAGE_PIN E14   IOSTANDARD LVCMOS33 } [get_ports { BLUE_1 }];
set_property -dict { PACKAGE_PIN E15   IOSTANDARD LVCMOS33 } [get_ports { RED_1 }];
set_property -dict { PACKAGE_PIN F18   IOSTANDARD LVCMOS33 } [get_ports {GREEN_1 }];


## PMOD SPI OLED Connections
set_property -dict { PACKAGE_PIN P17   IOSTANDARD LVCMOS33 } [get_ports { CS }];  # Chip Select
set_property -dict { PACKAGE_PIN P18   IOSTANDARD LVCMOS33 } [get_ports { MOSI }];  # Data out
set_property -dict { PACKAGE_PIN T18   IOSTANDARD LVCMOS33 } [get_ports { SCLK }];  # Serial Clock
set_property -dict { PACKAGE_PIN P15   IOSTANDARD LVCMOS33 } [get_ports { RES}];  #res
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { DC }];  # DC
set_property -dict { PACKAGE_PIN N15  IOSTANDARD LVCMOS33 } [get_ports { VCCEN }];  # Power Enable
set_property -dict { PACKAGE_PIN P16   IOSTANDARD LVCMOS33 } [get_ports { PMODEN }];  # PMOD Enable

## PMOD 2SPI OLED Connections
set_property -dict { PACKAGE_PIN V15   IOSTANDARD LVCMOS33 } [get_ports { CS1 }];  # Chip Select
set_property -dict { PACKAGE_PIN U12   IOSTANDARD LVCMOS33 } [get_ports { MOSI1 }];  # Data out
set_property -dict { PACKAGE_PIN T12   IOSTANDARD LVCMOS33 } [get_ports { SCLK1 }];  # Serial Clock
set_property -dict { PACKAGE_PIN T13   IOSTANDARD LVCMOS33 } [get_ports { RES1}];  # res
set_property -dict { PACKAGE_PIN R11   IOSTANDARD LVCMOS33 } [get_ports { DC1 }];  # DC
set_property -dict { PACKAGE_PIN T11  IOSTANDARD LVCMOS33 } [get_ports { VCCEN1 }];  # Power Enable
set_property -dict { PACKAGE_PIN U11   IOSTANDARD LVCMOS33 } [get_ports { PMODEN1 }];  # PMOD Enable


set_property -dict { PACKAGE_PIN T11   IOSTANDARD LVCMOS33 } [get_ports { TEST_MOSI }]; #io27
set_property -dict { PACKAGE_PIN U15   IOSTANDARD LVCMOS33 } [get_ports { TEST_CS }];
set_property -dict { PACKAGE_PIN V16   IOSTANDARD LVCMOS33 } [get_ports { TEST_CLK12 }];
set_property -dict { PACKAGE_PIN U17   IOSTANDARD LVCMOS33 } [get_ports { TEST_SDIN }];
set_property -dict { PACKAGE_PIN U18   IOSTANDARD LVCMOS33 } [get_ports { TEST_SCLK }];
set_property -dict { PACKAGE_PIN U16   IOSTANDARD LVCMOS33 } [get_ports { TEST_DC }];
set_property -dict { PACKAGE_PIN R13   IOSTANDARD LVCMOS33 } [get_ports { TEST_RES }];
set_property -dict { PACKAGE_PIN V14   IOSTANDARD LVCMOS33 } [get_ports { TEST_VCCEN }];
set_property -dict { PACKAGE_PIN V15  IOSTANDARD LVCMOS33 } [get_ports { TEST_PMODEN }];
set_property -dict { PACKAGE_PIN U12  IOSTANDARD LVCMOS33 } [get_ports { TEST_CLK }];
