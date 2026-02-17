`timescale 1ns / 1ps
`include "UART_header.vh" 
`define Uart_DEV (((`CLK/`Uart_Speed)/2)-1))
module UART_Baud_rate (input Clk ,output UART_Clk);
//---------------------//
reg UART_Clk_reg  ;
reg [21:0] Counter_UART_Clk_reg ;
//---------------------//
initial
  begin
  UART_Clk_reg = `LOW ; 
  Counter_UART_Clk_reg = 0;
  end 
//---------------------//
 //---------------------//
always @(posedge Clk )
  begin 
  Counter_UART_Clk_reg <= Counter_UART_Clk_reg + 1'b1 ;
  if (Counter_UART_Clk_reg < (`Uart_DEV)
    UART_Clk_reg <= UART_Clk_reg ; 
    else 
	 begin
	 UART_Clk_reg <= ~ UART_Clk_reg ;
	   Counter_UART_Clk_reg <= 0;
	 end
  end
//---------------------//	  
assign UART_Clk = UART_Clk_reg;	
//---------------------//	  
endmodule
