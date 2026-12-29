onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /mandelstage_tb/clk
add wave -noupdate /mandelstage_tb/zre
add wave -noupdate /mandelstage_tb/zim
add wave -noupdate /mandelstage_tb/cre
add wave -noupdate /mandelstage_tb/cim
add wave -noupdate /mandelstage_tb/re
add wave -noupdate /mandelstage_tb/im
add wave -noupdate /mandelstage_tb/diverge
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 fs} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits fs
update
WaveRestoreZoom {0 fs} {518 fs}
