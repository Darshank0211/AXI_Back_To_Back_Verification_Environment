module axi_tb_top;

bit aclk;       //clk declaration
bit aresetn;        //rst declaration

initial begin
    aclk=0;
forever #5 aclk=~aclk; // clock generation
end

initial begin 
    aresetn=0;  //reset declaration
    #10 aresetn=1;
end

axi_interface intf(aclk,aresetn); //creating interface handle {axi_interface(userdefined datatype)}

initial begin
axi_config_db::cb_intf=intf;
end

axi_test test_h();

//terminte code
initial begin
#2000;


$finish;    
end

endmodule


