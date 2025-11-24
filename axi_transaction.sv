// axi_transaction.sv
typedef enum { write, read, write_read } operation_t;
class axi_transaction;

  rand operation_t operation;

  // write address channel
  rand bit [3:0]  awid;
  rand  bit [31:0] awaddr;
  rand  bit [3:0]  awlen;
  rand  bit [2:0]  awsize;
  rand  bit [1:0]  awburst;
  rand  bit [1:0]  awlock;
  rand  bit [3:0]  awcache;
  rand  bit [2:0]  awprot;
        bit        awvalid;
        bit        awready;

  // read address channel
  rand bit [3:0]  arid;
  rand  bit [31:0] araddr;
  rand  bit [3:0] arlen;
  rand  bit [2:0] arsize;
  rand  bit [1:0] arburst;
  rand  bit [1:0] arlock;
  rand  bit [3:0] arcache;
  rand  bit [2:0] arprot;
        bit        arvalid;
        bit        arready;

  // write data channel
  rand bit [3:0]  wid;
  rand  bit [31:0] wdata[$];
  rand  bit [3:0]  wstrobe;
        bit        wlast;
        bit        wvalid;
        bit        wready;

  // read data channel
       bit [3:0]  rid;
       bit [31:0] rdata[$];
       bit [1:0]  rresp[$];
       bit        rlast;
       bit        rvalid;
       bit        rready;

  // write response channel
       bit [3:0]  bid;
       bit [1:0]  bresp;
       bit        bvalid;
       bit        bready;

  // bookkeeping helper used by monitor/slave
    //   bit [31:0] next_addr;

  // output signals
  function void print();
    $display("#############operation_type=%0d###########", operation);

    if (operation == write || operation == write_read) begin
      $display("################WRITE_ADDRESS_CHANNEL#################");
      $display("awid   =%0d", awid);
      $display("awaddr =%h", awaddr);
      $display("awlen  =%0d", awlen);
      $display("awsize =%0d", awsize);
      $display("awburst=%0d", awburst);
      $display("awlock =%0d", awlock);
      $display("awcache=%0d", awcache);
      $display("awprot =%0d", awprot);
      $display("awvalid=%0d", awvalid);
      $display("awready=%0d", awready);
    end

    if (operation == read || operation == write_read) begin
      $display("################READ_ADDRESS_CHANNEL#################");
      $display("arid   =%0d", arid);
      $display("araddr =%h", araddr);
      $display("arlen  =%0d", arlen);
      $display("arsize =%0d", arsize);
      $display("arburst=%0d", arburst);
      $display("arlock =%0d", arlock);
      $display("arcache=%0d", arcache);
      $display("arprot =%0d", arprot);
      $display("arvalid=%0d", arvalid);
      $display("arready=%0d", arready);
    end

    if (operation == write || operation == write_read) begin
      $display("################WRITE_DATA_CHANNEL#################");
      $display("wid   =%0d", wid);
      foreach (wdata[i]) $display("wdata[%0d]=%h", i, wdata[i]);
      $display("wstrobe =%b", wstrobe);
      $display("wlast =%0d", wlast);
      $display("wvalid=%0d", wvalid);
      $display("wready=%0d", wready);
    end

    if (operation == read || operation == write_read) begin
      $display("################READ_DATA_CHANNEL#################");
      $display("rid   =%0d", rid);
      foreach (rdata[i]) $display("rdata[%0d]=%0d", i, rdata[i]);
      foreach (rresp[i]) $display("rresp[%0d]=%0d", i, rresp[i]);
      $display("rlast =%0d", rlast);
      $display("rvalid=%0d", rvalid);
      $display("rready=%0d", rready);
    end

    if (operation == write || operation == write_read) begin
      $display("################WRITE_RESPONSE_CHANNEL#################");
      $display("bid    =%0d", bid);
      $display("bresp  =%0d", bresp);
      $display("bvalid =%0d", bvalid);
      $display("bready =%0d", bready);
    end
  endfunction
 
  



// keep size solved before elements
constraint order_c { solve awlen before wdata; }

constraint orderr_c { solve awsize before wdata;}

constraint orderrr_c {solve awaddr before araddr;}



 // link read and write addresses
//constraint araddr_c { araddr == awaddr; }



// size constraints
constraint wdata_c { wdata.size == (awlen + 1); }
constraint awlen_c { awlen < 3; }
constraint arlen_c { arlen < 3; }
constraint awsize_c { awsize < 3; }
constraint arsize_c { arsize < 3; }

// strobes
constraint wstrb_c {
  (awsize == 0) -> (wstrobe == 'b0001);
  (awsize == 1) -> (wstrobe == 'b0011);
  (awsize == 2) -> (wstrobe == 'b1111);
}

// wrap alignment
constraint w_wrap_c {
  (awburst == 2 && awsize == 1) -> (awaddr[0] == 0);
  (awburst == 2 && awsize == 2) -> (awaddr[1:0] == 2'b00);
}
constraint r_wrap_c {
  (arburst == 2 && arsize == 1) -> (araddr[0] == 0);
  (arburst == 2 && arsize == 2) -> (araddr[1:0] == 2'b00);
}

// burst limits
constraint awburst_c { awburst < 3; }
constraint arburst_c { arburst < 3; }

// fixed fields
constraint awcache_c { awcache == 0; }
constraint arcache_c { arcache == 0; }
constraint awlock_c  { awlock == 0; }
constraint arlock_c  { arlock == 0; }
constraint awprot_c  { awprot == 0; }
constraint arprot_c  { arprot == 0; }
constraint wid_c     { wid == awid; }

// data width constraints
constraint wdataa_c {
  foreach (wdata[i]) {
    if (awsize == 0) wdata[i][31:8]  == 0;
    else if (awsize == 1) wdata[i][31:16] == 0;
    else if (awsize == 2) wdata[i] != 0;
  }
}

constraint operation_c { operation == write_read;}



  
endclass

