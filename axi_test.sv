program axi_test();

axi_env axi_env_h;

//task run();
initial begin
axi_env_h=new();
axi_env_h.run();
end
//endtask

endprogram

