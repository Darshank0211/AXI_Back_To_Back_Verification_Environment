//independent to dependent
//tb_top
//  test
//      env 
//          gen
//              tx
//          bfm
//          mon
//          scb
//  interface
//  dut
//<<<----------------------------------------

`include "axi_config_db.sv";
`include "axi_transaction.sv";
`include "axi_gen.sv";
`include "axi_bfm.sv";
`include "axi_mon.sv";
`include "axi_coverage.sv";
`include "axi_slave_bfm.sv";
`include "axi_env.sv";
`include "axi_test.sv";
`include "axi_interface.sv";
`include "axi_tb_top.sv";

