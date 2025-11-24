class axi_coverage;

  // transaction received from monitor mailbox
  axi_transaction tx;

  // temporaries copied from tx before sampling
  int unsigned sample_awlen;
  int unsigned sample_awsize;
  int unsigned sample_awburst;
  int unsigned sample_awaddr;
  int unsigned sample_awid;

  // ------------------------------------------------------------------
  // Covergroup declaration (no clock/event, manual sampling)
  // ------------------------------------------------------------------
  covergroup cg;
    AWLEN:   coverpoint sample_awlen {
               bins len0 = {0};
               bins len1 = {1};
               bins len2 = {2};
             }
    AWSIZE:  coverpoint sample_awsize {
               bins BYTE      = {0};
               bins HALF_WORD = {1};
               bins WORD      = {2};
               illegal_bins SIZE_ILL = {[3:7]};
             }
    AWBURST: coverpoint sample_awburst {
               bins FIXED = {0};
               bins INCR  = {1};
               bins WRAP  = {2};
               illegal_bins BURST_ILL = {3};
             }
    
    
    
  endgroup

  // constructor: instantiate covergroup
  function new();
    cg = new();
  endfunction

  // copy fields and sample
  task sample_from_tx(axi_transaction t);
    sample_awlen   = t.awlen;
    sample_awsize  = t.awsize;
    sample_awburst = t.awburst;
    sample_awaddr  = t.awaddr;
    sample_awid    = t.awid;
    cg.sample(); // manual sampling
  endtask

  // run: consume mailbox and sample
  task run();
    forever begin
      axi_config_db::mon2cov.get(tx); // blocking get
      sample_from_tx(tx);
    end
  endtask

endclass

