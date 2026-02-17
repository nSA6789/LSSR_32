`timescale 1ns / 1ps
`include "UART_header.vh" 
//----------//
module UART_RX #(parameter  State_Wide = 3,Counter_wide = 4 )(input Main_CLK ,n_Reset , input UART_R_x ,
output reg[`BUS_WIDE-1:0]UART_R_x_Data_O ,output Busy_Flag,E_of_Rec,Data_Ready_Rx );
//----------------------------------------------//
reg [`BUS_WIDE-1:0] UART_R_x_Data_reg ;
reg [Counter_wide-1:0] Counter_reg; 
reg First_bit_reciveD ; 
reg Busy_Flag_reg,E_of_Rec_reg, Data_Ready_reg;
//----------//
localparam[State_Wide-1:0] IDLE = 1, START_Recive = 2, Recive = 3, Wait_for_STOP = 4;
reg [State_Wide-1:0]Current_State,Next_State;
//----------//
initial
 begin
 Current_State = IDLE;
 First_bit_reciveD =1'h0;
 Counter_reg = 4'h0;
 UART_R_x_Data_reg = `BUS_WIDE'hxx ;
 UART_R_x_Data_O = `BUS_WIDE'hxx ;
 Busy_Flag_reg = `LOW ;
 E_of_Rec_reg = `HIGH ;
 Data_Ready_reg = `LOW ;
 end
//----------// 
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
      IDLE :        begin
		            Next_State  = START_Recive ;  
		            end 
      //---------//	
      START_Recive : begin
                    if ((!UART_R_x)&&(!First_bit_reciveD))
		            Next_State =   Recive ;
		             else 
		              Next_State =   START_Recive ;
		            end 
      //---------//	
	   Recive :     begin
		            Next_State = (Counter_reg < (`BUS_WIDE-1))?Recive :Wait_for_STOP;	 
                    end 
		//---------//	
	  Wait_for_STOP :begin
	                if (UART_R_x)
		            Next_State =   IDLE ; 
		             else 
		              Next_State =   Wait_for_STOP ;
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
	Counter_reg <= 4'h0;
    UART_R_x_Data_reg <= `BUS_WIDE'h00 ;
    First_bit_reciveD <=1'h0;
    //UART_R_x_Data_O <= `BUS_WIDE'h00 ;
    Busy_Flag_reg<=`LOW ;
    E_of_Rec_reg <= `HIGH ;
    Data_Ready_reg <= `LOW ;
	end 
	else begin 
	Busy_Flag_reg<=`LOW ;
    E_of_Rec_reg <= `HIGH ;
//---------//	
	  case (Current_State)
	  //---------//	
      IDLE :        begin
		            Counter_reg <= 4'h0;
                    UART_R_x_Data_reg <= `BUS_WIDE'h00 ;
                    First_bit_reciveD<=1'h0;
                    Busy_Flag_reg <= `LOW ;
                    E_of_Rec_reg <= `HIGH ;
                    Data_Ready_reg <= `LOW ;
                    end 
      //---------//	
      START_Recive :begin
                    Busy_Flag_reg <= `HIGH ;
                    E_of_Rec_reg <= `LOW ;
		              Counter_reg <= 4'h0;
                    UART_R_x_Data_reg <= `BUS_WIDE'h00 ;
					end 
      //---------//	
	  Recive :      begin
	                Busy_Flag_reg <= `HIGH ;
                    E_of_Rec_reg <= `LOW ;
	                UART_R_x_Data_reg[Counter_reg]<=UART_R_x ;
	                Counter_reg<=Counter_reg +1'b1;
		             First_bit_reciveD<=1'h1;
					end 
      //---------//	
     Wait_for_STOP :begin
                    UART_R_x_Data_O <= UART_R_x_Data_reg;
                    Data_Ready_reg <= `HIGH ;
		            end 
	   //---------//	
     endcase 
	end
 end 
//----------------------------------------------// 
assign Busy_Flag = Busy_Flag_reg;
assign E_of_Rec = E_of_Rec_reg;
assign Data_Ready_Rx = Data_Ready_reg;
//----------//
endmodule
           
                                                                                          
                     
                     
                     
                     
                     
                     
                     
