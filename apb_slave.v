//======================================================
// Copyright © 2018 Deepcreatic Technologies Co.Ltd
// All rights reserved
//--------------------------------------------------------------------------------------------
// File Name ：apb_slave.v
// Author ：caixiaolong
// Creat Date ：2025-10-03
// Version ：1.0
// Function Description ：
//   APB从属模块
//======================================================
module apb_slave (
    clk,
    PCLK,
    PRESETn,
    PADDR,
    PENABLE,
    PWRITE,
    PREADY,
    PRDATA,
    PSLVERR,
    cmd_vld_i,
 //下列四个spi接口   
    mosi,
    miso,
    PSEL,//规定低电平有效

  pclk_negedge,
  pclk_posedge
);

parameter CMD_FLASH_WIDTH   = 8         ;
parameter ADDR_FLASH_WIDTH  = 24        ;
parameter ADDR_WIDTH        = 32        ;
parameter DATA_BYTE         = 8         ;

input clk                               ;
input  PCLK                             ;
input PRESETn                           ;
input PSEL                              ;
input PENABLE                           ;
input PWRITE                            ;
input cmd_vld_i                         ;
input  [ADDR_WIDTH-1:0]PADDR            ;
output reg PREADY                       ; //高位表示从机现在是空闲状态可以接受主机的命令
output reg PSLVERR                      ;
output reg [ADDR_WIDTH-1:0]PRDATA           ;
input   miso                            ;
output  reg mosi                        ; //mosi是flash的输入，miso是flash的输出

input pclk_negedge      ;         
input pclk_posedge      ;
reg [CMD_FLASH_WIDTH-1 :0]flash_cmd     ;
reg [ADDR_FLASH_WIDTH-1 :0]flash_addr   ;
reg [DATA_BYTE-1 :0]rec_byte_data       ;

reg flash_rec_end;          //标志mosi传输结束，控制开始dummy cycle
reg mosi_send;              //控制mosi传输
reg dummy_end;             // 标志dummy cycle结束，开始ciso传输
reg spi_start,spi_end;

reg [3:0]count_dummy;
reg [3:0]count_miso;


reg PSELN; //spi采用低电平有效
always @(*) begin
  PSELN <= ~PSEL;
end
always @(*) begin
    flash_cmd   <= PADDR[31:24] ;
    flash_addr  <= PADDR[23:0]  ;
end

always @(*) begin
    spi_start <= PENABLE&&(!PSELN);
end

always @(*) begin
    if(cmd_vld_i)
    begin PREADY  <= 0; end
end
/*-----------------------------------------------\
 --            写入flash的地址          --
\-----------------------------------------------*/
integer count_mosi;
always @(posedge clk or negedge PRESETn) begin
    if (!PRESETn) begin
        PREADY  <= 1;
        PSLVERR <= 0;
        flash_rec_end <= 0;
        count_dummy <= 4'd0;
        dummy_end <=0;
        spi_end <=0;
        mosi_send <= 0;
        count_mosi <= 0;
        count_dummy[3:0] <= 0;
        count_miso[3:0] <= 0;
        rec_byte_data <= 0;
        PRDATA <= 0;
        PSELN <= 1;
    end  
end

always @( negedge PCLK) begin
    if (spi_start) begin                //APB的state进入ACCESS，开始把地址等数据传入flash
        case (PWRITE)
            1'b0:begin 
                if(!mosi_send) begin                      //读数据////当!mosi_send与spi_start都有效时才开始传输
                    if(count_mosi<32) begin
                        if (PENABLE&&(!PSELN)&&pclk_negedge) begin
                            mosi <= PADDR[31-count_mosi];
                            count_mosi <= count_mosi + 1;
                        end
                        else begin 
                                count_mosi <= count_mosi;
                        end
                    end
                    else begin
                        count_mosi <= 0;
                        mosi_send <= 1; 
                        flash_rec_end <=1;                   
                    end             
                end
            end                     
            1'b1:PREADY <= 1; //后面再写该模块
        endcase
    end
end   


/*-----------------------------------------------\
 --            读出flash的一个字节数据          --
\-----------------------------------------------*/

//dummy cycle
always @(negedge PCLK) begin
    if(flash_rec_end) begin    
        if (count_dummy == 4'd7) begin  //过渡8个周期，第九个周期开始读出数据
            dummy_end <=1;              //代表dummy周期过去了，提醒rec_byte_data要接受miso的数据了
            count_dummy <= 4'd0;
            flash_rec_end <=0;
        end
        else begin
            if (pclk_negedge) begin
                count_dummy <= count_dummy + 4'd1;
            end
        end
    end                         
end    

reg [7:0]test_data;
initial test_data[7:0]=8'b10111011;
//从flash采集数据
always @(posedge PCLK) begin
    if (dummy_end) begin
        if(count_miso<8) begin
            if(pclk_posedge) begin
               rec_byte_data[7-count_miso] <=test_data[count_miso];
               count_miso <= count_miso +1;
            end
        end
        else begin 
            count_miso<=0;
            PREADY <= 1;
            spi_end <=1;
            dummy_end <=0;
            PRDATA[7:0]<=rec_byte_data[7:0];
        end
    end
end


endmodule