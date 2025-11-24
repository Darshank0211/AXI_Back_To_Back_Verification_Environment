class axi_bfm;

axi_transaction tx;

virtual axi_interface bintf;//without virtual interface is static to convert static to dynamic we add virtual keyword

int bfm_cnt;

task run();


bintf=axi_config_db::cb_intf;
//@(posedge bintf.aresetn);

forever begin

@(posedge bintf.aclk or posedge bintf.aresetn);
tx=new();
axi_config_db::gen2bfm.get(tx);
bfm_cnt++;
$display("%0t Driving tx %0d awlen=%0d", $time,bfm_cnt, tx.awlen);
$display("bfm print start");
tx.print();
$display("bfm print end");
driver_logic(tx);


end
endtask

task driver_logic(axi_transaction tx);

    if(bintf.aresetn==0)begin
     reset_signals(tx);
    end

    else if(tx.operation==write)begin
    write_address(tx);
    write_data(tx);
    write_response(tx);
    end

    else if(tx.operation==read) begin
    read_address(tx);
    read_data(tx);
    end

        else if(tx.operation==write_read) begin
                tx.araddr  = tx.awaddr;
                tx.arlen   = tx.awlen;
                tx.arsize  = tx.awsize;
                tx.arburst = tx.awburst; 

    //fork                                    //fork & join used for parallely doing write and read operation
    //begin //add some delay if ur using fork join otherwise read never
    //happens correctly
	
    write_address(tx);
    write_data(tx);
    write_response(tx);
        //end

        //begin
    
    read_address(tx);
    read_data(tx);
        //end
        //join
        end
endtask

task write_address(axi_transaction tx);

@(posedge bintf.aclk)
bintf.driver_cb.awid    <= tx.awid   ;
bintf.driver_cb.awaddr  <= tx.awaddr ;
bintf.driver_cb.awlen   <= tx.awlen  ;
bintf.driver_cb.awsize  <= tx.awsize ;
bintf.driver_cb.awburst <= tx.awburst;
bintf.driver_cb.awlock  <= tx.awlock ;
bintf.driver_cb.awcache <= tx.awcache;
bintf.driver_cb.awprot  <= tx.awprot ;
bintf.driver_cb.awvalid <= 1'b1;

//@(posedge bintf.aclk);//valid controlling
//bintf.awvalid=0;      //
//@(posedge bintf.aclk);//
//bintf.awvalid=1;      //


@( posedge bintf.aclk);
while(!bintf.driver_cb.awready) begin   
    @(posedge bintf.aclk);
end

bintf.driver_cb.awvalid <=0;



endtask

task write_data(axi_transaction tx);

for(int i=0;i<=tx.awlen;i++) begin  
bintf.driver_cb.wdata   <=tx.wdata.pop_back();//popback used coz wdata is a queue.
bintf.driver_cb.wid     <=tx.wid   ; 
bintf.driver_cb.wstrobe <=tx.wstrobe ;
bintf.driver_cb.wvalid  <=1'b1;

if(i==tx.awlen) begin
bintf.driver_cb.wlast <=1'b1 ;// the last beat of the burst should get a flag so this is used.
end

@( posedge bintf.aclk);
while(!bintf.driver_cb.wready) begin
    @(posedge bintf.aclk);
end
end
bintf.driver_cb.wlast <= 1'b0;
bintf.driver_cb.wvalid<= 1'b0;
endtask

task write_response(axi_transaction tx);


bintf.driver_cb.bready  <= 1'b1     ;
@( posedge bintf.aclk);
while(!bintf.driver_cb.bvalid)begin
 @(posedge bintf.aclk);
 if(bintf.driver_cb.bvalid==1) begin
tx.bid      <= bintf.driver_cb.bid      ; 
tx.bresp    <= bintf.driver_cb.bresp    ; 
end
end
 
endtask

task read_address(axi_transaction tx);


bintf.driver_cb.arid   <= tx.arid    ;
bintf.driver_cb.araddr <= tx.araddr ;
bintf.driver_cb.arlen  <= tx.arlen  ;
bintf.driver_cb.arsize <= tx.arsize ;
bintf.driver_cb.arburst<= tx.arburst;
bintf.driver_cb.arlock <= tx.arlock ;
bintf.driver_cb.arcache<= tx.arcache;
bintf.driver_cb.arprot <= tx.arprot ;
bintf.driver_cb.arvalid<= 1'b1;
@( posedge bintf.aclk);
while(!bintf.driver_cb.arready)begin
    
    @(posedge bintf.aclk);
end

bintf.driver_cb.arvalid <= 0;

endtask

task read_data(axi_transaction tx);
    

tx.rlast    =bintf.driver_cb.rlast  ; 
tx.rvalid   =bintf.driver_cb.rvalid ;


for(int i=0;i<=tx.arlen;i++) begin
         bintf.driver_cb.rready <=1 ;
        while(!bintf.driver_cb.rvalid) begin
        @(posedge bintf.aclk);
    end

tx.rid  = bintf.driver_cb.rid ;  
tx.rdata.push_front(bintf.driver_cb.rdata)  ; 
tx.rresp.push_front(bintf.driver_cb.rresp)  ; 
@(posedge bintf.aclk);

end
bintf.driver_cb.rready<=0;

endtask


task reset_signals(axi_transaction tx);

    
  // AW channel (address)
  bintf.driver_cb.awid    <= '0;
  bintf.driver_cb.awaddr  <= '0;
  bintf.driver_cb.awlen   <= '0;
  bintf.driver_cb.awsize  <= '0;
  bintf.driver_cb.awburst <= '0;
  bintf.driver_cb.awlock  <= '0;
  bintf.driver_cb.awcache <= '0;
  bintf.driver_cb.awprot  <= '0;
  bintf.driver_cb.awvalid <= 1'b0;


  // W channel (write data)
  bintf.driver_cb.wdata   <= '0;
  bintf.driver_cb.wid     <= '0;
  bintf.driver_cb.wstrobe <= '0;
  bintf.driver_cb.wvalid  <= 1'b0;
  bintf.driver_cb.wlast   <= 1'b0;

  // B channel (write response)
  bintf.driver_cb.bready <= 1'b0;
  tx.bvalid <= 1'b0;
  tx.bid    <= '0;
  tx.bresp  <= '0;

  // AR channel (read address)
  bintf.driver_cb.arid    <= '0;
  bintf.driver_cb.araddr  <= '0;
  bintf.driver_cb.arlen   <= '0;
  bintf.driver_cb.arsize  <= '0;
  bintf.driver_cb.arburst <= '0;
  bintf.driver_cb.arlock  <= '0;
  bintf.driver_cb.arcache <= '0;
  bintf.driver_cb.arprot  <= '0;
  bintf.driver_cb.arvalid <= 1'b0;


  // R channel (read data)
  bintf.driver_cb.rready <= 1'b0;
  tx.rvalid <= 1'b0;
  tx.rid    <= '0;
//  tx.rdata <= '0;
//  tx.rresp  <= '0;
  tx.rlast  <= 1'b0;


  endtask


endclass

