class axi_gen;
axi_transaction tx;

bit [31:0]last_address;

int gen_cnt;

task run();
repeat(7) begin
    gen_cnt++;
    $display("Generated tx %0d", gen_cnt);
tx=new();
if (!tx.randomize()) $error("Randomization failed");


$display("gen_print_start");
tx.print();
$display("gen_print_end");
axi_config_db::gen2bfm.put(tx);
end
endtask


endclass

