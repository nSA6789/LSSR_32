`timescale 1ns / 1ps
`include "UART_header.vh" 
`define HIGH 1'b1 
`define LOW 1'b0 
`define ADDR_WIDE 18
`define MEM_ADDR 18'h7
`define Chess_test_1_val 32'hAAAAAAAA
`define Chess_test_2_val 32'h55555555
`define LAST_ADDR  18'h3FFFF 
`define MEM_OFF  LssR32_Reset_reg<=0;
`define MEM_ON  LssR32_Reset_reg<=1;
//-----------------------//
module Top_level_LSSR32 #(parameter State_Wide = 6)( input Main_CLK ,input UART_R_x , inout [31:0] data, output  [17:1] addr ,output HA_0,output LA_0,
output [7:0] n_CS,output n_WE,n_OE,n_LB,n_UB,output UART_Tx );
//-----------------------//
wire CLK_60Mhz  ;
//-----------------------//
reg LssR32_Reset_reg ,LssR32_R_or_W_reg ; 
reg [31:0] data_buff;  
reg [31:0]Read_Data_buff ; 
reg [31:0] data_to_write  ; 
reg [18:0] addr_buff_reg ; 
reg [2:0] Block_Num_reg; 
wire LssR32_Busy_flag ,LssR32_Done_Flag;
wire [31:0] LssR32_data_buff_wire ;
wire [`BUS_WIDE_Rx-1:0] Data_buff_RX ; 
reg [`BUS_WIDE_Rx-1:0] Data_buff_RX_reg ; 
//-----------------------//
reg [1:0] Num_of_test_reg ;
//-----------------------//
wire [31:0] RNG ;
reg [31:0] Temp_RNG_reg ;
//-----------------------//
reg [21:0] SuCCess ;
reg [21:0] NOT_SuCCess ;
reg [2:0]  Cs_Counter; 
//-----------------------//
//-----------------------//
//UART 
wire Busy_Flag_UART_tx,Busy_Flag_UART_rx,E_of_Rec,Data_Ready_Rx;
reg UART_tx__ON_OFF_reg ,UART_rx__ON_OFF_reg;
wire UART_Clk;
//-----------------------//
//Nextion
reg  Nextion_trans_ON_OFF;
wire Tr_done ;
reg [2:0]STR_N ;
//-----------------------//
//1 block - n_CS = hEE
//2 block - n_CS = hDD
//3 block - n_CS = hBB 
//4 block - n_CS = h77
//-----------------------//
localparam[State_Wide-1:0] W_for_Screen=0,ST_1=1,ST_2=2,ST_3=3,ST_4=4,ST_5=5,ST_6=6,ST_7=7,
                           ST_8=8,ST_9=9,ST_10=10,ST_11=11,ST_12 = 12,ST_13 = 13,
									ST_14 = 14,ST_15 = 15,ST_16 = 16,ST_17 = 17;
reg [State_Wide-1:0]Current_State,Next_State;
//-----------------------//
//---------//
UART_Baud_rate U_2 ( .Clk(CLK_60Mhz) ,.UART_Clk(UART_Clk));
//----------//
UART_RX NUM_2 (.Main_CLK(UART_Clk) ,.n_Reset(UART_rx__ON_OFF_reg) , .UART_R_x(UART_R_x),//UART_SPEED 9600 bot
.UART_R_x_Data_O (Data_buff_RX), .Busy_Flag(Busy_Flag_UART_rx),.E_of_Rec(E_of_Rec),.Data_Ready_Rx(Data_Ready_Rx));
//----------// 
Clock_LSSR32 U_3 (.CLKIN_IN (Main_CLK), 
                    .CLKFX_OUT(CLK_60Mhz) 
                    /*CLKIN_IBUFG_OUT*/
						         );
//----------// 
LssR32 U_4 (.Mem_CLK(CLK_60Mhz) ,.n_Reset(LssR32_Reset_reg) ,.data(data),.addr(addr), .HA_0(HA_0),.LA_0(LA_0),
 .n_CS(n_CS),.n_WE(n_WE),.n_OE(n_OE),.n_LB(n_LB),.n_UB(n_UB),
//----//
 .data_buff(LssR32_data_buff_wire), .addr_buff(addr_buff_reg),.Block_Num(Block_Num_reg) , .R_or_W(LssR32_R_or_W_reg) , .Busy_flag(LssR32_Busy_flag) ,.Done_Flag(LssR32_Done_Flag)          
    );
//-----------------------//
 RNG_LFSR U_5( .Main_Clk(CLK_60Mhz) , .Out_RNG_DATA (RNG));
 //-----------------------//
  Nextion_send_data_FIFO U_6(.Main_CLK(CLK_60Mhz),.UART_Clk(UART_Clk),.n_Reset(Nextion_trans_ON_OFF),
 .STR_N(STR_N),.UART_Tx(UART_Tx),.Busy_Flag_UART_tx(Busy_Flag_UART_tx),.E_of_Tr(E_of_Tr),.Tr_done(Tr_done) );
// //-----------------------//
initial 
  begin 
  Cs_Counter = 0;
  LssR32_Reset_reg= 0;
  LssR32_R_or_W_reg  = 1;
  data_buff = 0;
  addr_buff_reg = 0;
  Block_Num_reg = 0;
  Current_State = 0;
  data_to_write = 0;
  addr_buff_reg = 0 ;//`MEM_ADDR; 
  data_buff = 32'hzz;
  SuCCess = 0 ;
  NOT_SuCCess = 0;
  Nextion_trans_ON_OFF = `LOW;
  UART_rx__ON_OFF_reg = `HIGH ;
  Num_of_test_reg = 2'b00 ; 
  end 
//---------------------------------------------//
always @ ( posedge CLK_60Mhz  ) 
	begin
	   Current_State<=Next_State ;
	end
//-------------------------// 
always @ (*)
	begin
	Data_buff_RX_reg = Data_buff_RX ;
	case (Current_State)
		//---------//	
     W_for_Screen  :begin
		           if ((Data_Ready_Rx)&&(!Tr_done)) 
					  Next_State = ST_1; 
					    else 
					  Next_State = W_for_Screen; 
					  end 
      //---------//	
		ST_1 :     begin
	              Next_State = ST_2 ;
                 end 
      //---------//	
		ST_2 :     begin
		           if ((LssR32_Done_Flag)&&(!LssR32_Busy_flag))
		           Next_State = ST_2 ; 
                  else 
                 Next_State = ST_3 ;
					  end 
      //---------//	
		ST_3 :     begin
		           if ((!LssR32_Done_Flag)&&(LssR32_Busy_flag))
		           Next_State = ST_3 ; 
                  else 
                 Next_State = ST_4 ;
		           end 
      //---------//	
	   ST_4 :     begin
                 Next_State = ST_5;  
                 end 
		//---------//	
		ST_5 :     begin
		             if ((LssR32_Done_Flag)&&(!LssR32_Busy_flag))  
		             Next_State = ST_5 ; 
		              else
		             Next_State = ST_6 ;
		           end
		//---------//	
	   ST_6 :     begin
		            if ((!LssR32_Done_Flag)&&(LssR32_Busy_flag))
		            Next_State = ST_6 ; 
                  else 
                  Next_State = ST_7 ;
		           end 
		//---------//	
	   ST_7 :     begin
		            Next_State = ST_8 ;
                 end 
		//---------//		
      ST_8 :     begin
		            Next_State = ST_9 ;
                 end 
		//---------//		
		ST_9 :     begin
		           if (addr_buff_reg <=`LAST_ADDR )
		            Next_State = ST_1; 
						else 
		            Next_State = ST_10; 
					  end 
      //---------//	
      ST_10 :     begin
		            Next_State = ST_11;
		            end 
      //---------//	
		ST_11 :    begin
		          if (Cs_Counter < 4 )
					   Next_State = ST_1 ; 
					  else 	
						Next_State = ST_12 ;
		           end 
      //---------//	
		ST_12:     begin 
		           Next_State = ST_13 ;
		           end 
      //---------//	
		ST_13:     begin 
		           if (!Tr_done)
                 Next_State = ST_13; 
                  else 
                 Next_State = ST_14; 
		           end 
	   //---------//	
		ST_14:     begin  
		           Next_State =   W_for_Screen ; 
		           end 
	   //---------//	
		ST_15:      begin
		            case  (Data_buff_RX)
		               //---------//
					    1,2,3  :begin Next_State = ST_2;   end 		
							default: Next_State = W_for_Screen ;
						endcase 
		            end 
		//---------//					
   default: Next_State = W_for_Screen ;
	 endcase
	end 
//-------------------------// 
always @ ( posedge CLK_60Mhz  ) 
	begin
//---------//	
//---------//	
 case (Current_State)
      //---------//	
     W_for_Screen: begin
		           `MEM_OFF
					    end 
     //---------//	
	   ST_1 :     begin
		           `MEM_OFF
					  if (Data_buff_RX==1) begin data_to_write <= `Chess_test_1_val; Num_of_test_reg <= 0; end
					  else if (Data_buff_RX == 2  ) begin data_to_write <= `Chess_test_2_val ; Num_of_test_reg <= 1; end
					  else if (Data_buff_RX == 3  ) begin  data_to_write <= RNG ;  Temp_RNG_reg <= RNG ; Num_of_test_reg <= 2; end  
					  else begin data_to_write <=0 ; Num_of_test_reg <= 2'b00; end
					  WRite_MEM (Cs_Counter,addr_buff_reg,data_to_write);
					  UART_rx__ON_OFF_reg <= `LOW ;
					  end 
      //---------//	
		ST_2 :     begin
		           `MEM_ON
					  WRite_MEM (Cs_Counter,addr_buff_reg,data_to_write);
		           end 
      //---------//	
	   ST_3 :     begin
                // Empty Action
					  end 
		//---------//	
		ST_4 :     begin
		           `MEM_OFF
		           end
		//---------//	
	   ST_5 :     begin
		          `MEM_ON
                 REad_MEM (Cs_Counter,addr_buff_reg);
		           end 
     //---------//		
      ST_6 :     begin
		           data_buff <= 32'hzz;
					   Read_Data_buff <=LssR32_data_buff_wire;
		           end 
		//---------//		
      ST_7 :     begin
		           Compare_data (Num_of_test_reg );
		          `MEM_OFF
					  end 
		//---------//	
      ST_8 :     begin
		           addr_buff_reg <= addr_buff_reg +1'b1 ;
		           end 
      //---------//	
		ST_9 :     begin
		            // Empty Action
					  end 
      //---------//	
      ST_10 :    begin
		           Cs_Counter<=Cs_Counter+1 ;
		           addr_buff_reg <= 0 ;
					  end 
      //---------//	
		ST_11 : begin 		           
		           //NO Action
						end 
      //---------//	
		ST_12 : begin 
		           Nextion_trans_ON_OFF <= `LOW;
					   if (SuCCess== 1048576) STR_N <= 1 ;
						  else STR_N <= 2 ;
						 end 
      //---------//	
		ST_13 : begin 
		            Nextion_trans_ON_OFF <= `HIGH;   
                   UART_rx__ON_OFF_reg <= `LOW ;  
		          end 
      //---------//	
		ST_14 :  begin
		              Nextion_trans_ON_OFF <= `LOW;
						  UART_rx__ON_OFF_reg <= `HIGH ;
						   Cs_Counter <= 0;
					       SuCCess <= 0 ;
					        NOT_SuCCess <= 0;
		          end
	   //---------//
		 ST_15:    begin
		           // No Action 
		            end 
		//---------//	
		endcase 
end
//-----------------------//
task WRite_MEM (input[2:0] Block_Num  ,input [17:0] addr_buff  ,input [31:0] data_to_send );
 begin 
  Block_Num_reg <=Block_Num;
  LssR32_R_or_W_reg<=1 ;
  data_buff <= data_to_send;
  addr_buff_reg<=addr_buff_reg;
end 
endtask
 //---------//
task REad_MEM (input [2:0] Block_Num  ,input [17:0] addr_buff );
 begin 
  Block_Num_reg <=Block_Num;
  LssR32_R_or_W_reg<=0 ;
  addr_buff_reg<=addr_buff_reg; // addr_buff_reg ðàíüøå ñòîÿëà 
  data_buff <= 32'hzz;
  Read_Data_buff<= LssR32_data_buff_wire;
end 
endtask
 //---------//
task Compare_data (input [1:0] Number_of_test );
 begin 
  case (Num_of_test_reg)
   //---------//	
	0: begin
	    if (Read_Data_buff == `Chess_test_1_val ) 
		  SuCCess <= SuCCess+1 ;
		 else 
		  NOT_SuCCess <= NOT_SuCCess +1 ;
		end
   //---------//	
   1 : begin
	    if (Read_Data_buff == `Chess_test_2_val ) 
		  SuCCess <= SuCCess+1 ;
		 else 
		  NOT_SuCCess <= NOT_SuCCess +1 ;
		  end 
   //---------//
	2 : begin
	    if (Read_Data_buff == Temp_RNG_reg) 
		  SuCCess <= SuCCess+1 ;
		 else 
		  NOT_SuCCess <= NOT_SuCCess +1 ;
		 end 
   //---------//
	default: Num_of_test_reg <= 0 ;
  endcase	
 end 
endtask 
//---------//
//-----------------------//
assign LssR32_data_buff_wire = data_buff;
//---------// 
//-----------------------//
endmodule

