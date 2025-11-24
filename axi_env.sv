class axi_env;

axi_gen         axi_gen_h;
axi_bfm         axi_bfm_h;
axi_mon     axi_mon_h;
axi_slave_bfm   axi_sbfm_h;
axi_coverage    axi_cov_h;


function new();
    axi_gen_h=new();
    axi_bfm_h=new();
    axi_mon_h=new();
    axi_sbfm_h=new();
    axi_cov_h = new();
endfunction

task run();

 fork
    begin
    axi_gen_h.run;//generate tx
    end
    
    begin
    axi_bfm_h.run;//tx2pinwiggle
    end
    
    begin
    axi_mon_h.run;//pinwiggle2tx
    end

        begin
    axi_cov_h.run;//coverage
        end

    begin
    axi_sbfm_h.run;//checking logic
    end
 join
 
endtask
endclass

