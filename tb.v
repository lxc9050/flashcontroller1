//======================================================
// Copyright © 2018 Deepcreatic Technologies Co.Ltd
// All rights reserved
//--------------------------------------------------------------------------------------------
// File Name ：tb.v
// Author ：caixiaolong
// Creat Date ：2025-10-03
// Version ：1.0
// Function Description ：
//   顶层仿真测试模块
//======================================================
`timescale 1ns / 1ns
module toptb(

    );
reg clk;
reg prst_n_i;
reg [71:0]cmd_i;
reg cmd_vld_i;
wire [31:0]prdata;
wire mosi;
reg miso;

initial begin
    clk =0;
    #10 prst_n_i=1;
    #10 prst_n_i=0;
    #10 begin
    cmd_i=72'h00FB72C91A00000000;
        prst_n_i=1;
        cmd_vld_i=1;
        end
    #20 cmd_vld_i=0;
end
always #10 clk=~clk;

top top1(
.clk(clk),
.prst_n_i(prst_n_i),
.cmd_i(cmd_i),
.cmd_vld_i(cmd_vld_i),
.prdata(prdata),  
.mosi(mosi),
.miso(miso)
);

endmodule
