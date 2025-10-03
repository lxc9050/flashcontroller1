//======================================================
// Copyright © 2018 Deepcreatic Technologies Co.Ltd
// All rights reserved
//--------------------------------------------------------------------------------------------
// File Name ：apb_master.v
// Author ：caixiaolong
// Creat Date ：2025-10-03
// Version ：1.0
// Function Description ：
//   APB主控模块
//======================================================
module apb_master
#(
    parameter                           RD_FLAG                     = 8'b0                 ,
    parameter                           WR_FLAG                     = 8'b1                 ,
    parameter                           RW_WIDTH                    = 8                    ,
    parameter                           ADDR_WIDTH                  = 32                   ,
    parameter                           DATA_WIDTH                  = 32                   ,
    parameter                           CMD_WIDTH                   = RW_WIDTH   +         
                                                   ADDR_WIDTH +
                                                   DATA_WIDTH       //72
)(
//-- system signal
 input                        clk                 ,
 input                        prst_n_i            ,//

 input                        cmd_vld_i           , //cmd_vld_i表示输入的命令信号有效，
 input              [CMD_WIDTH-1: 0]cmd_i         ,//命令信号=读/写命令+地址+数据

//-- apb interface，发送或接受到从机的信号
 output reg         [ADDR_WIDTH-1: 0]paddr_o      ,
 output reg                   pwrite_o            ,
 output reg                   psel_o              ,
 output reg                   penable_o           ,
 output reg         [DATA_WIDTH-1: 0]pwdata_o     ,
 input              [DATA_WIDTH-1: 0]prdata_i     ,
 input                        pready_i            ,  //表示从机是空闲状态，准备好接受命令了
 input                        pslverr_i           ,
 output reg         [DATA_WIDTH-1:0]cmd_rd_data_buf      
);

//-- FSM state
parameter IDLE   = 1;
parameter SETUP  = 2;
parameter ACCESS = 3;

//-- current state and next state
reg [1:0] state                       ;
reg [1:0] next_state                  ;
reg       start_flag                  ; //开始传输标志
//reg cmd_rd_data_buf   ; //存储读到的数据



/*-----------------------------------------------\
 --             表示'开始传输标志'的转移         --
\-----------------------------------------------*/

always @(posedge clk or negedge prst_n_i) begin
  if (!prst_n_i) begin
    start_flag <= 1'b0;
  end
  else if (cmd_vld_i && pready_i) begin   
    start_flag <= 1'b1;
  end
  else begin
    start_flag <= 1'b0;
  end
end
  /*表示什么时候传输，cmd_vld_i高位表示输入的命令信号有效，
pready_i高位时表示数据准备好了/或者说从机的数据已经发完了 */

/*-----------------------------------------------\
 --               APB状态更新             --
\-----------------------------------------------*/
always @ (posedge clk or negedge prst_n_i) begin
  if (!prst_n_i) begin
    state <= IDLE;
  end
  else begin
    state <= next_state;
  end
end

/*-----------------------------------------------\
 --               状态转移条件            --
\-----------------------------------------------*/
always @ (*) begin
  case(state)
    IDLE  :if(start_flag)begin
             next_state = SETUP;
           end
           else begin
             next_state = IDLE;
           end

    SETUP :next_state = ACCESS;
          
    ACCESS:if (!pready_i)begin
             next_state = ACCESS;
           end
            else if(start_flag)begin          //表示从机数据传输完毕但是有新的命令了，进入SETUP状态继续传输信号
             next_state = SETUP;
           end
           else if(!cmd_vld_i && pready_i)begin  //表示从机数据传输完毕并且没有新的命令了，进入IDLE状态
             next_state = IDLE;
           end
  endcase
end

/*-----------------------------------------------\
 --                 数据传输结果           --
\-----------------------------------------------*/
always @ (posedge clk or negedge prst_n_i) begin
  if (!prst_n_i) begin
    pwrite_o  <= 1'b0;
    psel_o    <= 1'b0;
    penable_o <= 1'b0;
    paddr_o   <= {(ADDR_WIDTH){1'b0}};
    pwdata_o  <= {(DATA_WIDTH){1'b0}};
    cmd_rd_data_buf <= 0;
  end
  
  else if (next_state == IDLE) begin
    psel_o    <= 1'b0;
    penable_o <= 1'b0;
  end

  else if(next_state == SETUP)begin
    psel_o    <= 1'b1;
    penable_o <= 1'b0;
    paddr_o   <= cmd_i[CMD_WIDTH-RW_WIDTH-1:DATA_WIDTH]; //地址数据
    //-- read
    if(cmd_i[CMD_WIDTH-1:CMD_WIDTH-8] == RD_FLAG)begin 
      pwrite_o <= 1'b0;
    end
    //-- write
    else begin
      pwrite_o  <= 1'b1;
      pwdata_o  <= cmd_i[DATA_WIDTH-1:0];
    end
  end

  else if(next_state == ACCESS)begin
    penable_o <= 1'b1;
  end
end

/*-----------------------------------------------\
 --            存储读的数据          --
\-----------------------------------------------*/
always @ (posedge clk or negedge prst_n_i) begin
  if (!prst_n_i) begin
    cmd_rd_data_buf <= {(DATA_WIDTH){1'b0}};
  end
  else if (pready_i && psel_o && penable_o) begin
    cmd_rd_data_buf <= prdata_i;
  end
end

endmodule