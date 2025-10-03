//======================================================
// Copyright © 2018 Deepcreatic Technologies Co.Ltd
// All rights reserved
//--------------------------------------------------------------------------------------------
// File Name ：clk.v
// Author ：caixiaolong
// Creat Date ：2025-10-03
// Version ：1.0
// Function Description ：
//   时钟分频模块
//======================================================
module clk (
    clk,
    PRESETn,
    pclk,
    pclk_posedge,
    pclk_negedge
);
//(100mhz分频到1mhz)
input clk,PRESETn;
output reg pclk;
reg [6:0]clk_cnt;
reg pclkn;
output pclk_negedge,pclk_posedge;

always@(posedge clk or negedge PRESETn)
 begin
  if(!PRESETn)
    begin
     clk_cnt<=0;
     pclk<=0;
    end
  else 
    begin
     //(100mhz分频到1mhz)
       if(clk_cnt==7'd1)
          begin
            pclk<=~pclk;
            clk_cnt<=0;
          end
       else
         begin
          clk_cnt<=clk_cnt+1; 
         end
    end
 end

always@(posedge clk or negedge PRESETn) begin
  if(!PRESETn) begin
    pclk <=0;
  end
  else pclkn <= pclk;
end

assign pclk_negedge = (~pclk)&pclkn;     //pclk的下降沿
assign pclk_posedge = pclk&(~pclkn); //pclk的上升沿
endmodule
