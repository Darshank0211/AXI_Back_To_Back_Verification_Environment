interface axi_interface(input bit aclk,aresetn);



//write address channel
logic [ 3:0] awid   ;
logic [31:0] awaddr ;
logic [ 3:0] awlen  ;
logic [ 2:0] awsize ;
logic [ 1:0] awburst;
logic [ 1:0] awlock ;
logic [ 3:0] awcache;
logic [ 2:0] awprot ;
logic        awvalid;
logic        awready;

//read address channel

logic [ 3:0] arid   ;
logic [ 31:0]araddr ;
logic [ 3:0] arlen  ;
logic [ 2:0] arsize ;
logic [ 1:0] arburst;
logic [ 1:0] arlock ; 
logic [ 3:0] arcache;
logic [ 2:0] arprot ;
logic        arvalid;
logic        arready;

//write data channel signals
logic [ 3:0] wid    ;
logic [31:0] wdata  ;
logic [ 3:0] wstrobe; 
logic        wlast  ;
logic        wvalid ;
logic        wready ;

// read data channel signals 

logic [ 3:0] rid   ;
logic [31:0] rdata ;
logic [ 1:0] rresp ;
logic        rlast ;
logic        rvalid;
logic        rready;

// write response channel signals
logic [3:0]  bid   ;
logic [1:0]  bresp ;
logic        bvalid;
logic        bready;

clocking driver_cb@(posedge aclk);

default input #1 output #1;

//write address channel signals
output  awid   ;    
output  awaddr ;
output  awlen  ;
output  awsize ;
output  awburst;
output  awlock ;
output  awcache;
output  awprot ;
output  awvalid;
input   awready;
       
//read address channel signals
       
output  arid   ;
output  araddr ;
output  arlen  ;
output  arsize ;
output  arburst;
output  arlock ;
output  arcache;
output  arprot ;
output  arvalid;
input   arready; 
       
//write data channel signals

output  wid    ;
output  wdata  ;
output  wstrobe;
output  wlast  ;
output  wvalid ;
input   wready ; 
   
//read data channel signals

input   rid   ;
input   rdata ;
input   rresp ;
input   rlast ;
input   rvalid;
output  rready; 

//read response channel signals

input   bid   ;
input   bresp ;
input   bvalid;
output  bready; 

endclocking


clocking monitor_cb@(posedge aclk);

default input #1 output #1;

//write address channel signals
input  awid   ;    
input  awaddr ;
input  awlen  ;
input  awsize ;
input  awburst;
input  awlock ;
input  awcache;
input  awprot ;
input  awvalid;
input  awready;
       
//read address channel signals
       
input  arid   ;
input  araddr ;
input  arlen  ;
input  arsize ;
input  arburst;
input  arlock  ;
input  arcache;
input  arprot ;
input  arvalid;
input  arready; 
       
//write data channel signals

input  wid    ;
input  wdata  ;
input  wstrobe;
input  wlast  ;
input  wvalid ;
input  wready ; 
   
//read data channel signals

input  rid   ;
input  rdata ;
input  rresp ;
input  rlast ;
input  rvalid;
input  rready; 

//read response channel signals

input   bid   ;
input   bresp ;
input   bvalid;
input   bready; 

endclocking

modport driver (clocking driver_cb,input aclk,aresetn);

modport monitor (clocking monitor_cb,input aclk,aresetn);

//-------------------------------------------------------\\
//----------------------assertions-----------------------\\
//-------------------------------------------------------\\

//------------------------------------------------------------------------------
//------------------------write_channel_stability-------------------------------
//------------------------------------------------------------------------------

property aw_stable;
  @(posedge aclk) disable iff (!aresetn)
     $rose(awvalid) |-> ##1 $stable({awaddr, awid, awlen, awsize, awburst}) until awready;
endproperty

assert_aw_stable: assert property (aw_stable)
else $error("AW channel stability FAILED: awaddr,awid,awlen,awsize,awburst changed before AWREADY");

//------------------------------------------------------------------------------
//-------------------------wlast------------------------------------------------
//------------------------------------------------------------------------------

int beat_cnt;

always @(posedge aclk or negedge aresetn) begin
  if (!aresetn) begin
    beat_cnt <= 0;
  end else if (awvalid && awready) begin
    beat_cnt <= awlen+1; // initialize burst length
  end else if (wvalid && wready && beat_cnt > 0) begin
    beat_cnt <= beat_cnt - 1;
  end
end

property wlast_on_final_beat;
  @(posedge aclk) disable iff (!aresetn)
    (wvalid && wready && (beat_cnt == 1)) |-> wlast;
endproperty

assert_wlast_on_final_beat: assert property (wlast_on_final_beat)
  else $error("WLAST FAILED: not asserted on final beat (beat_cnt==0)");

//-------------------------------------------------------------------------------
//------------------------read_address_stability---------------------------------
//-------------------------------------------------------------------------------

property ar_stable;
  @(posedge aclk) disable iff (!aresetn)
     $rose(arvalid) |-> ##1 $stable({araddr, arid, arlen, arsize, arburst}) until arready;
endproperty

assert_ar_stable: assert property (ar_stable)
else $error("AR channel stability FAILED: araddr,arid,arlen,arsize,arburst changed before ARREADY");

//--------------------------------------------------------------------------------
//-------------------------read_data_resp-----------------------------------------
//--------------------------------------------------------------------------------

int r_beat_cnt;

always @(posedge aclk or negedge aresetn) begin
  if (!aresetn) begin
    r_beat_cnt <= 0;
  end else if (arvalid && arready) begin
    r_beat_cnt <= arlen + 1;
  end else if (rvalid && rready && r_beat_cnt > 0) begin
    r_beat_cnt <= r_beat_cnt - 1;
  end
end

property rlast_on_final_beat;
  @(posedge aclk) disable iff (!aresetn)
    (rvalid && rready && $past(r_beat_cnt,1) == 1) |-> rlast;
endproperty

assert_r_data: assert property (rlast_on_final_beat)
  else $error("Rlast not asserted in final beat");

//---------------------------------------------------------------------------------
//-------------------------after adresss 1 clk cycle_difference_data---------------
//---------------------------------------------------------------------------------

property wdata_after_aw;
  @(posedge aclk) disable iff (!aresetn)
    (awvalid && awready) |-> ##1 wvalid;
endproperty
assert_wdata_after_aw: assert property (wdata_after_aw)
  else $error("W channel did not start after AW handshake");

//-----------------------------------------------------------------------------------
//------------------bresp after wlast------------------------------------------------
//-----------------------------------------------------------------------------------

property bresp_after_wlast;
  @(posedge aclk) disable iff (!aresetn)
    (wvalid && wready && wlast) |-> ##[1:$] bvalid;
endproperty
assert_bresp_after_wlast: assert property (bresp_after_wlast)
  else $error("BRESP not seen after final W beat");
 
//------------------------------------------------------------------------------------
//-------------------------read data after ar handshake
////----------------------------------------------------------------------------------

property rdata_after_ar;
  @(posedge aclk) disable iff (!aresetn)
    (arvalid && arready) |-> ##[1:$] rvalid;
endproperty
assert_rdata_after_ar: assert property (rdata_after_ar)
  else $error("R channel did not start after AR handshake");
  

endinterface

