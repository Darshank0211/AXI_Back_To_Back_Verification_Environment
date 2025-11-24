vlog -work work -vopt -sv -stats=none +cover=bcesft C:/Users//Desktop/axi_2022/top.svh
vsim -coverage -assertdebug -voptargs=+acc work.axi_tb_top -l output.log
add wave -position insertpoint sim:/axi_tb_top/intf/*
run -all
coverage report -cvg -details
coverage report -codeAll
coverage report -assert -details
coverage save -onexit apb_coverage_with_assert.ucdb
