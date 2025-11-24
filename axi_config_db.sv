class axi_config_db;

static virtual axi_interface cb_intf;//virtual (to conv static to dynamic) static(used to create a common memory)

static mailbox gen2bfm=new();
static mailbox mon2scb=new();
static mailbox mon2cov=new();


endclass
