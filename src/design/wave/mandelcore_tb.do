onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /mandelcore_tb/DUT/clk_i
add wave -noupdate /mandelcore_tb/DUT/rst_ni
add wave -noupdate /mandelcore_tb/DUT/iters_i
add wave -noupdate /mandelcore_tb/DUT/cre_base_i
add wave -noupdate /mandelcore_tb/DUT/cim_base_i
add wave -noupdate /mandelcore_tb/DUT/cre_incr_i
add wave -noupdate /mandelcore_tb/DUT/host_valid_i
add wave -noupdate /mandelcore_tb/DUT/host_ready_o
add wave -noupdate /mandelcore_tb/DUT/res_valid_o
add wave -noupdate /mandelcore_tb/DUT/res_idx_o
add wave -noupdate -radix decimal /mandelcore_tb/DUT/res_divcnt_o
add wave -noupdate /mandelcore_tb/DUT/busy
add wave -noupdate /mandelcore_tb/DUT/iteration
add wave -noupdate /mandelcore_tb/DUT/idx_cnt
add wave -noupdate /mandelcore_tb/DUT/divcnts
add wave -noupdate /mandelcore_tb/DUT/diverged
add wave -noupdate /mandelcore_tb/DUT/cre
add wave -noupdate /mandelcore_tb/DUT/zn_re
add wave -noupdate /mandelcore_tb/DUT/zn_im
add wave -noupdate /mandelcore_tb/DUT/diverge
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {13475990240 fs} 0}
quietly wave cursor active 1
configure wave -namecolwidth 223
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
WaveRestoreZoom {13401052499 fs} {13794222470 fs}
