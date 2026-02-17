`timescale 1ns / 1ps
`include "UART_header.vh" 
module UART_tx #(parameter  State_Wide = 3 , Counter_wide = 8 )( input Main_CLK ,n_Reset , input [`BUS_WIDE-1:0] Data , 
output UART_Tx , Busy_Flag , E_of_Tr  );
//----------------------------------------------//
reg [`BUS_WIDE-1:0] Data_reg ;
reg UART_Tx_reg ,Busy_Flag_reg ,E_of_Tr_reg ;  
reg [`BUS_WIDE:0] Counter_reg; 
//----------//
localparam[State_Wide-1:0] IDLE = 1, START = 2, TRANS = 3, STOP = 4;
reg [State_Wide-1:0]Current_State,Next_State;
//----------//
//----------//
initial 
  begin 
   UART_Tx_reg = `HIGH ;
   Busy_Flag_reg = `LOW ;
   E_of_Tr_reg = `HIGH ;
	Current_State = IDLE;
	Counter_reg = 0 ;
	Data_reg =1'b0 ;
  end 
//----------------------------------------------//
always @ ( posedge Main_CLK or negedge n_Reset ) 
	begin
	if (!n_Reset) Current_State<=IDLE;
	   else
	    Current_State<=Next_State ;
	end
//-------------------------// 
always @ (*)
	begin
		case (Current_State)
		//---------//	
      IDLE :      begin
		            Next_State  = START ;  
		            end 
      //---------//	
      START :     begin
		            Next_State =   TRANS ;
		            end 
      //---------//	
	   TRANS :     begin
                  Next_State = (Counter_reg < (`BUS_WIDE-1))?TRANS :STOP;	 
                  end 
		//---------//	
	   STOP :      begin
		            Next_State =   IDLE ; 
						end 
		//---------//					
     default: Next_State = IDLE ;
	 endcase
	end 
//-------------------------// 
always @ ( posedge Main_CLK  or negedge  n_Reset) 
	begin
//---------//	
	if (!n_Reset) begin
	Data_reg<=8'b0 ;
	UART_Tx_reg <= `HIGH ;
	Busy_Flag_reg<=`LOW ;
	E_of_Tr_reg <= `HIGH ;
	Counter_reg <= `LOW ;
	end 
	else begin 
	//Data_reg<=8'b0 ;
	Busy_Flag_reg<=`LOW ;
	E_of_Tr_reg <= `HIGH ;
	
	//---------//	
	  case (Current_State)
	  //---------//	
      IDLE :     begin
		           UART_Tx_reg <= `HIGH ;
                 Busy_Flag_reg <= `LOW ;
					  E_of_Tr_reg <= `HIGH ;
                 end 
      //---------//	
      START :    begin
		           UART_Tx_reg <= `LOW ;
                 Busy_Flag_reg <= `HIGH ;
                 Data_reg <= Data ;
					  E_of_Tr_reg <= `LOW ;
					  end 
      //---------//	
	   TRANS :    begin
		           Busy_Flag_reg <= `HIGH ;
					  E_of_Tr_reg <= `LOW ;
		           Counter_reg <= Counter_reg+1'b1;
		           Data_reg <= Data_reg>>1;
		           UART_Tx_reg <= Data_reg[0];
					  end 
      //---------//	
      STOP :     begin
		           UART_Tx_reg <= `HIGH ;
					  Busy_Flag_reg <= `LOW ;
					  E_of_Tr_reg <= `HIGH ;
					  Counter_reg <= 0 ;
					  end 
	   //---------//	
     endcase 
	end
 end 
//----------------------------------------------//
assign UART_Tx = UART_Tx_reg;
assign Busy_Flag =  Busy_Flag_reg;
assign E_of_Tr = E_of_Tr_reg;
//----------------------------------------------//
endmodule

