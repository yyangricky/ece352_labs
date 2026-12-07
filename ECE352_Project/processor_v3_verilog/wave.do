onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /multicycle_tb/reset
add wave -noupdate /multicycle_tb/clock
add wave -noupdate -divider {Hex Display}
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/HEX_display/in3
add wave -noupdate -divider {multicycle.v inputs}
add wave -noupdate /multicycle_tb/KEY
add wave -noupdate /multicycle_tb/SW
add wave -noupdate -divider {multicycle.v outputs}
add wave -noupdate /multicycle_tb/LEDG
add wave -noupdate /multicycle_tb/LEDR
add wave -noupdate /multicycle_tb/HEX0
add wave -noupdate /multicycle_tb/HEX1
add wave -noupdate /multicycle_tb/HEX2
add wave -noupdate /multicycle_tb/HEX3
add wave -noupdate /multicycle_tb/HEX4
add wave -noupdate /multicycle_tb/HEX5
add wave -noupdate /multicycle_tb/HEX6
add wave -noupdate /multicycle_tb/HEX7

# Week 1 debugging
add wave -noupdate -divider "Instruction, State, Count"
add wave -noupdate /multicycle_tb/DUT/Control/instr
add wave -noupdate /multicycle_tb/DUT/Control/state
add wave -noupdate /multicycle_tb/DUT/Control/count_en
add wave -noupdate /multicycle_tb/DUT/curCycleCount

add wave -noupdate -divider "k Registers"
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/RF_block/k3

add wave -noupdate -divider "v Registers"
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr0
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr1
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr2
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr3
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr4
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr5
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr6
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr7
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr8
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr9
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr10
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr11
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr12
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr13
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr14
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/VRF_block/vr15

add wave -noupdate -divider "Memory"
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/DataMem/data
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/DataMem/q
add wave -noupdate -radix hexadecimal /multicycle_tb/DUT/DataMem/address
add wave -noupdate /multicycle_tb/DUT/DataMem/wren
add wave -noupdate /multicycle_tb/DUT/DataMem/MemRead

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {2500 ns} 0}
configure wave -namecolwidth 227
configure wave -valuecolwidth 57
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1000
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {2500 ns}
