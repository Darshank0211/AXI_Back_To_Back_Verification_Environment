// axi_mon.sv
class axi_mon;

  axi_transaction w_tx[int];
  axi_transaction r_tx[int];

  virtual axi_interface mon_intf;
  int mon_cnt;

  task run();
    mon_intf = axi_config_db::cb_intf;
    forever begin
      @(posedge mon_intf.aclk or posedge mon_intf.aresetn);
 //     #0;
      monitor_logic();
    end
  endtask

  task monitor_logic();
    // local declarations first
    bit [3:0] id;

    // sample AW handshake
    if (mon_intf.monitor_cb.awvalid && mon_intf.monitor_cb.awready) begin
        mon_cnt++;
        $display("%0t AW handshake #%0d id=%0d", $time, mon_cnt, mon_intf.monitor_cb.awid);

      id = mon_intf.monitor_cb.awid;
      w_tx[id] = new();
      w_tx[id].awid    = mon_intf.monitor_cb.awid;
      w_tx[id].awaddr  = mon_intf.monitor_cb.awaddr;
      w_tx[id].awlen   = mon_intf.monitor_cb.awlen;
      w_tx[id].awsize  = mon_intf.monitor_cb.awsize;
      w_tx[id].awburst = mon_intf.monitor_cb.awburst;
      w_tx[id].awlock  = mon_intf.monitor_cb.awlock;
      w_tx[id].awcache = mon_intf.monitor_cb.awcache;
      w_tx[id].awprot  = mon_intf.monitor_cb.awprot;
      w_tx[id].awvalid = mon_intf.monitor_cb.awvalid;
      w_tx[id].awready = mon_intf.monitor_cb.awready;
  //    w_tx[id].next_addr = mon_intf.monitor_cb.awaddr;
    end

    // sample W handshake 
    if (mon_intf.monitor_cb.wvalid && mon_intf.monitor_cb.wready) begin
      id = mon_intf.monitor_cb.wid;
      if (!w_tx.exists(id)) w_tx[id] = new();
      w_tx[id].wdata.push_back(mon_intf.monitor_cb.wdata);
      w_tx[id].wid     = mon_intf.monitor_cb.wid;
      w_tx[id].wstrobe = mon_intf.monitor_cb.wstrobe;
      w_tx[id].wlast   = mon_intf.monitor_cb.wlast;
      w_tx[id].wvalid  = mon_intf.monitor_cb.wvalid;
      w_tx[id].wready  = mon_intf.monitor_cb.wready;
    end

    // sample B handshake
    if (mon_intf.monitor_cb.bvalid && mon_intf.monitor_cb.bready) begin
      id = mon_intf.monitor_cb.bid;
      if (!w_tx.exists(id)) w_tx[id] = new();
      w_tx[id].bid    = mon_intf.monitor_cb.bid;
      w_tx[id].bresp  = mon_intf.monitor_cb.bresp;
      w_tx[id].bvalid = mon_intf.monitor_cb.bvalid;
      w_tx[id].bready = mon_intf.monitor_cb.bready;
      // transaction complete: remove id
      axi_config_db::mon2cov.put(w_tx[id]);
      w_tx.delete(id);
    end

    // sample AR handshake
    if (mon_intf.monitor_cb.arvalid && mon_intf.monitor_cb.arready) begin
      id = mon_intf.monitor_cb.arid;
      r_tx[id] = new();
      r_tx[id].arid    = mon_intf.monitor_cb.arid;
      r_tx[id].araddr  = mon_intf.monitor_cb.araddr;
      r_tx[id].arlen   = mon_intf.monitor_cb.arlen;
      r_tx[id].arsize  = mon_intf.monitor_cb.arsize;
      r_tx[id].arburst = mon_intf.monitor_cb.arburst;
      r_tx[id].arlock  = mon_intf.monitor_cb.arlock;
      r_tx[id].arcache = mon_intf.monitor_cb.arcache;
      r_tx[id].arprot  = mon_intf.monitor_cb.arprot;
      r_tx[id].arvalid = mon_intf.monitor_cb.arvalid;
      r_tx[id].arready = mon_intf.monitor_cb.arready;
//      r_tx[id].next_addr = mon_intf.monitor_cb.araddr;
    end

    // sample R handshake 
    if (mon_intf.monitor_cb.rvalid && mon_intf.monitor_cb.rready) begin
        #0;
      
      id = mon_intf.monitor_cb.rid;
      if (!r_tx.exists(id)) r_tx[id] = new();
      r_tx[id].rdata.push_back(mon_intf.monitor_cb.rdata);
      r_tx[id].rresp.push_back(mon_intf.monitor_cb.rresp);
      r_tx[id].rid    = mon_intf.monitor_cb.rid;
      r_tx[id].rlast  = mon_intf.monitor_cb.rlast;
      r_tx[id].rvalid = mon_intf.monitor_cb.rvalid;
      r_tx[id].rready = mon_intf.monitor_cb.rready;

      if (mon_intf.monitor_cb.rlast) begin
      axi_config_db::mon2cov.put(r_tx[id]);

        // transaction complete: remove id
        r_tx.delete(id);
      end
    end
  endtask
endclass

