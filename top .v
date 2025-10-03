//======================================================
// Copyright © 2018 Deepcreatic Technologies Co.Ltd
// All rights reserved
//--------------------------------------------------------------------------------------------
// File Name ：top .v
// Author ：caixiaolong
// Creat Date ：09/29/2018 03:35:03 AM
// Version ：1.0
// Function Description ：
//   顶层模块，负责连接各子模块
//======================================================
module top (
clk,
prst_n_i,
cmd_i,
cmd_vld_i,
prdata,  
mosi,
miso
);
//端口声明
input clk;
input prst_n_i;
input wire [71:0]cmd_i;
input cmd_vld_i;
output wire [31:0]prdata;

output mosi;
input miso;

wire mid_psel_o,mid_penable_o,mid_pwrite_o;
wire [31:0]mid_paddr_o;
wire mid_pready_i,mid_PSLVERR;
wire [31:0]mid_prdata_i;
wire mid_pclk,mid_posedge,mid_negedge;

apb_master apb(
  .clk(clk)          ,
  .prst_n_i(prst_n_i)     ,
  .cmd_i(cmd_i)        ,
  .paddr_o(mid_paddr_o)      ,
  .cmd_vld_i(cmd_vld_i),
  .pwrite_o(mid_pwrite_o),
  .psel_o(mid_psel_o)       ,
  .penable_o(mid_penable_o)    ,
  .pwdata_o(pwdata_o)     ,
  .prdata_i(mid_prdata_i)     ,
  .pready_i(mid_pready_i)     ,
  .pslverr_i(mid_PSLVERR)     ,
  .cmd_rd_data_buf(prdata)
);


apb_slave spi(
    .clk(clk),
    .PCLK(mid_pclk),
    .PRESETn(prst_n_i),
    .PADDR(mid_paddr_o),
    .PENABLE(mid_penable_o),
    .PWRITE(mid_pwrite_o),
    .PREADY(mid_pready_i),
    .PRDATA(mid_prdata_i),
    .PSLVERR(mid_PSLVERR),
    .cmd_vld_i(cmd_vld_i),
    .mosi(mosi),
    .miso(miso),
    .PSEL(mid_psel_o),//规定低电平有效
    .pclk_negedge(mid_negedge),
    .pclk_posedge(mid_posedge)
);


clk clk1(
    .clk(clk),
    .PRESETn(prst_n_i),
    .pclk(mid_pclk),
    .pclk_posedge(mid_posedge),
    .pclk_negedge(mid_negedge)
);
endmodule
