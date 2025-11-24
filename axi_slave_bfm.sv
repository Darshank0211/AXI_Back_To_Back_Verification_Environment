// it should generate awready, arready, bvalid, bid, bresp, rdata, rvalid, rresp, rid
// it should be memory storing write data
class axi_slave_bfm;

  axi_transaction tx_wrA[int]; // associative array of transaction type
  axi_transaction tx_rdA[int]; // associative array of transaction type
  
  bit [31:0] write_addr_t;
  bit [3:0 ] write_len_t;
  bit [2:0 ] write_size_t;
  bit [31:0] read_addr_t;
  bit [3:0] read_len_t;
  bit [2:0] read_size_t;
  bit [3:0 ] rid;

  axi_transaction rx;
  virtual axi_interface vif;
  bit [7:0] memA[int]; // big memory

  //----------------------------------------
  // WRITE RESPONSE TASK
  //----------------------------------------
  task do_write_resp(bit [3:0] bid);
    
    bit ready_f;
    #0;
    vif.bresp  = 2'b00;
    vif.bvalid = 1;
    vif.bid    = bid;
    ready_f    = 0;
    while (ready_f == 0) begin
      @(posedge vif.aclk);
      if (vif.bready) begin
        ready_f = 1;
      end
    end
    vif.bvalid = 0;
  endtask


  //----------------------------------------
  // MAIN SLAVE BFM RUN TASK
  //----------------------------------------
  task run();
      
    vif = axi_config_db::cb_intf;
    forever begin
      @(posedge vif.aclk or posedge vif.aresetn);
      if (vif.awvalid == 0) vif.awready = 0;
      if (vif.wvalid  == 0) vif.wready  = 0;
      if (vif.arvalid ==0) vif.arready =0;
      if(vif.rready ==0) vif.rready =0; 

      //--------------------------------WRITE__ADDRESS__CHANNEL------------------------------------//
      if (vif.awvalid) begin
        tx_wrA[vif.awid]         = new();
        tx_wrA[vif.awid].awaddr  = vif.awaddr;
        tx_wrA[vif.awid].awlen   = vif.awlen;
        tx_wrA[vif.awid].awsize  = vif.awsize;
        tx_wrA[vif.awid].awid    = vif.awid;
        tx_wrA[vif.awid].awprot  = vif.awprot;
        tx_wrA[vif.awid].awcache = vif.awcache;
        tx_wrA[vif.awid].awlock  = vif.awlock;
    tx_wrA[vif.awid].awburst = vif.awburst;
        vif.awready              = 1;
      end

      //--------------------------------WRITE__DATA__CHANNEL----------------------------------------//
      if (vif.wvalid) begin
       //   #0;
        write_addr_t  = tx_wrA[vif.wid].awaddr;
        write_len_t   = tx_wrA[vif.wid].awlen;
        write_size_t  = tx_wrA[vif.wid].awsize;
        vif.wready    = 1;
        for (int i = 0; i <= write_len_t+1; i++) begin
          case (write_size_t)
            0 : begin // 1 byte
              case (vif.wstrobe)
                4'b0001: memA[write_addr_t] = vif.wdata[7:0];
                4'b0010: memA[write_addr_t] = vif.wdata[15:8];
                4'b0100: memA[write_addr_t] = vif.wdata[23:16];
                4'b1000: memA[write_addr_t] = vif.wdata[31:24];
                default: $display("ERROR");
              endcase
              write_addr_t = write_addr_t + 1;
            end
            1 : begin // 2 bytes
              case (vif.wstrobe)
                4'b0011: begin
                  memA[write_addr_t]   = vif.wdata[7:0];
                  memA[write_addr_t+1] = vif.wdata[15:8];
                end
                4'b1100: begin
                  memA[write_addr_t]   = vif.wdata[23:16];
                  memA[write_addr_t+1] = vif.wdata[31:24];
                end
                default: $display("ERROR");
              endcase
              write_addr_t = write_addr_t + 2;
            end
            2 : begin // 4 bytes
              memA[write_addr_t]   = vif.wdata[7:0];
              memA[write_addr_t+1] = vif.wdata[15:8];
              memA[write_addr_t+2] = vif.wdata[23:16];
              memA[write_addr_t+3] = vif.wdata[31:24];
              write_addr_t = write_addr_t + 4;
              $display("write_addr_t = %h", write_addr_t);
            end
            default: $display("ERROR");
          endcase
          @(posedge vif.aclk);
          if (vif.wlast) begin
            @(posedge vif.aclk);
            do_write_resp(vif.awid);
          end
        end // for
      end // if wvalid



     //-------------------------------READ__ADDRESS__CHANNEL------------------------------------//
      if (vif.arvalid) begin // master has given valid read address
         // #0;
        $display("raddr command");
        tx_rdA[vif.arid]         = new();
        tx_rdA[vif.arid].araddr  = vif.araddr;
        tx_rdA[vif.arid].arlen   = vif.arlen;
        tx_rdA[vif.arid].arsize  = vif.arsize;
        tx_rdA[vif.arid].arid    = vif.arid;
        tx_rdA[vif.arid].arprot  = vif.arprot;
        tx_rdA[vif.arid].arcache = vif.arcache;
        tx_rdA[vif.arid].arlock  = vif.arlock;
    tx_rdA[vif.arid].arburst = vif.arburst;
        vif.arready              = 1;
      end

      //--------------------------------READ__DATA__CHANNEL----------------------------------------//
      if (tx_rdA.num() > 0) begin
        $display("tx_rdA size = %d   %t", tx_rdA.num(), $time);
                vif.rvalid    = 0;

        if (vif.rready) begin
        //#0;
            tx_rdA.first(rid);
            rx = tx_rdA[rid];
            read_addr_t = rx.araddr;
            read_len_t  = rx.arlen;
            read_size_t = rx.arsize;

          for (int i = 0; i <= read_len_t+1; i++) begin
            @(posedge vif.aclk);
            case (read_size_t)
              0: begin
              
                vif.rvalid = 1;
                vif.rdata  = memA[read_addr_t];
                vif.rresp  = 0;
                vif.rid    = vif.arid;
                read_addr_t = read_addr_t + 1;
        
              end
              1: begin
              
                vif.rvalid = 1;
                vif.rdata  = {memA[read_addr_t+1], memA[read_addr_t]};
                vif.rresp  = 0;
                vif.rid    = vif.arid;
                read_addr_t = read_addr_t + 2;
              end
              2: begin
              
                vif.rvalid = 1;
                vif.rdata  = {memA[read_addr_t+3], memA[read_addr_t+2], memA[read_addr_t+1], memA[read_addr_t]};
                vif.rresp  = 0;
                vif.rid    = vif.arid;
                read_addr_t = read_addr_t + 4;
                $display("read_addr_t = %h", read_addr_t);
              end
            endcase
        if(vif.rvalid&&vif.rready)begin
        vif.rlast =(rx.arlen==0);
        if(rx.arlen ==0) begin
            break;
        end
            
        if ((rx.arlen!=0)&&(i == read_len_t+1))begin
            
                vif.rlast = 1'b1;
        end
    end
               
          end // for
          @(posedge vif.aclk);
          vif.rlast  = 1'b0;
          vif.rvalid = 1'b0;
        end
        tx_rdA.delete(rid);
      end // if tx_rdA.num()>0
    end // forever

  endtask

endclass

