`timescale 1ns / 1ps
`define HIGH 1'b1 
`define LOW 1'b0 
`define BUS_WIDE 8 
`define Am_OF_Data_pack 1   
`define AM_OF_Save_data 3 
module Nextion_send_data_FIFO#(parameter State_Wide = 6 , Chars = 8)(input Main_CLK,n_Reset,UART_Clk,input[2:0] STR_N ,output UART_Tx,Busy_Flag_UART_tx,E_of_Tr,Tr_done );
//-----------------------//  
reg [8*Chars-1:0] String [`AM_OF_Save_data-1:0]; 
reg n_Reset_FIFO,FIFO_WE,FIFO_RE;
reg Tr_done_reg  ; 
reg [`BUS_WIDE-1:0] FIFO_Data_In ;
wire [`BUS_WIDE-1:0] FIFO_Data_Out;
reg Zero_Flag ; 
//-----------------------//    
reg UART_tx__ON_OFF_reg,Start_Conversion ;
integer  Char_count ;
wire[`BUS_WIDE-1:0] Data_to_Screen ;
integer Data_Counter ; 
integer String_Counter ;
integer fin_FF_counter ; 
integer Data_Package_counter ;  
wire [6:0] wr_pointer,rd_pointer;
//-----------------------// 
//-----------------------//  
localparam[State_Wide-1:0] IDLE= 0,ST_0=1,ST_1=2,ST_2=3,ST_3=4,ST_4=5,ST_5=6,ST_6=7,ST_7=8,
                           ST_8=9,ST_9=10,ST_10=11,ST_11=12,ST_12 =13,ST_13 =14,
                           ST_14 =15,ST_15 =16,ST_16 =17,ST_17 =18,ST_18 =19,ST_19 =20,ST_20 =21,
                           ST_21 =22,ST_22 =23,ST_23 =24;
reg [State_Wide-1:0]Current_State,Next_State;    
//-----------------------//        
 UART_tx t_1(  .Main_CLK(UART_Clk) ,.n_Reset(UART_tx__ON_OFF_reg) , .Data(FIFO_Data_Out), 
 .UART_Tx(UART_Tx) , .Busy_Flag(Busy_Flag_UART_tx) , .E_of_Tr(E_of_Tr)); 
//-----------------------//        
//-----------------------//   
 fifo_1 t_4 ( .Main_CLK(Main_CLK) ,.n_Reset(n_Reset_FIFO),.WE(FIFO_WE),.RE(FIFO_RE) , .Data_In(FIFO_Data_In) ,
  .Data_Out(FIFO_Data_Out) ,.FIFO_Empty(FIFO_Empty) ,.FIFO_Full(FIFO_Full),.wr_pointer(wr_pointer),.rd_pointer(rd_pointer) );
//-----------------------// 
 initial 
begin
 String[0] = "t3.txt=\""; 
 String[1] = "PASS\""; 
 String[2] = "ERROR\"";
 String_Counter = 0;
 n_Reset_FIFO = `LOW;
 Current_State = 0;
 Char_count = 8'd8; 
 FIFO_RE = `LOW;
 FIFO_WE = `LOW;
 Start_Conversion = `LOW;
 Data_Counter = 0;
 UART_tx__ON_OFF_reg = `LOW; 
 fin_FF_counter = 0; 
 Data_Package_counter = 0 ;
 Tr_done_reg = `LOW; 
 Zero_Flag = 0 ;
end
//-------------------------//   
always @ ( posedge Main_CLK or negedge n_Reset ) 
	begin
	if (!n_Reset) Current_State<= IDLE;
	else 
	   Current_State<=Next_State ;
	end
//-------------------------// 
always @ (*)
	begin
	case (Current_State)
	   //---------//	
	  IDLE:       begin
	              Next_State = ST_0; 
	              end
		//---------//	
      ST_0 :      begin // send First String data to FIFO 
		          Next_State = ST_1; 
			      end 
      //---------//	
		ST_1 :    begin
		          if(FIFO_Data_In )
                  Next_State = ST_2;
                   else 
                  Next_State = ST_3; 
		          end 
      //---------//	
		ST_2 :     begin
		           Next_State = ST_0;
		           end 
      //---------//      
        ST_3 :     begin //  Prepare to send  Second  String data to FIFO 
                    Next_State = ST_4;
                  end 
        //---------// 
        ST_4 :    begin //send  Second  String data to FIFO  
                   Next_State = ST_5;      
                  end       
        //---------//    
        ST_5 :    begin 
          if ((!FIFO_Data_In)&&(!Zero_Flag))  Next_State =  ST_18;  // Check first zero in String 
               else if ((!FIFO_Data_In)&&(Zero_Flag)) Next_State =  ST_7;  
                  else Next_State = ST_6;  
                   end
        //---------//  
        ST_6 :    begin 
                  Next_State = ST_4;        
                  end       
        //---------//  Send 3 0xFF
        ST_7 :    begin 
                   Next_State = ST_8;               
                   end       
       //---------//
        ST_8 :    begin 
                  if (fin_FF_counter < 3) 
                    Next_State = ST_7; 
                    else 
                    Next_State = ST_9;        
                   end       
        //---------//
        ST_9 :    begin // Counting Data_Package
                   Next_State = ST_10;        
                  end       
       //---------//
        ST_10 :    begin 
                   if (Data_Package_counter<`Am_OF_Data_pack)  
                   Next_State = ST_0;
                    else
                   Next_State = ST_11; 
                  end       
        //---------//
        ST_11 :    begin  //Read from FIFO
                    Next_State = ST_12; 
                   end       
        //---------//
        ST_12 :    begin 
                   Next_State = ST_13;    
                   end       
       //---------//
        ST_13 :    begin //Start UART transmission
                    if ((!Busy_Flag_UART_tx)&&(E_of_Tr))  
                     Next_State = ST_13;   
                     else
                    Next_State = ST_14;
                   end       
        //---------//
        ST_14 :    begin 
                  if ((Busy_Flag_UART_tx)&&(!E_of_Tr))  
                   Next_State = ST_14;  
                    else 
                    Next_State = ST_15;    
                  end       
       //---------//
        ST_15 :    begin 
                   if (!FIFO_Empty)
                    Next_State = ST_11; 
                     else 
                    Next_State = ST_16;  
                    end   
       //---------//
        ST_16 :    begin 
                   Next_State = ST_17;  
                   end   
        //---------//
         ST_17 :  begin 
                    Next_State = ST_17;  
                   end   
       //---------//
         ST_18 : begin   // zero flag  _No send DATA  
                   Next_State = ST_4;
                   end 
       //---------//
   default: Next_State = ST_0 ;
     endcase
 end 
//-------------------------//  
always @ ( posedge Main_CLK  ) 
     begin
 //---------//   
  if (!n_Reset) begin
  
  FIFO_RE <= `LOW;
  FIFO_WE <= `LOW;
  n_Reset_FIFO <= `LOW;
  Start_Conversion <= `LOW;
  UART_tx__ON_OFF_reg <= `LOW;
  Char_count <= 8'd8; 
  String_Counter <= 0;
  fin_FF_counter<=0;
  Data_Package_counter <= 0 ;
  n_Reset_FIFO <= `LOW;
  Data_Counter<=0;
  Zero_Flag <= `LOW;
  end
  else 
 //---------//    
 case (Current_State)
//---------//	
       IDLE:    begin
                FIFO_RE <= `LOW;
                FIFO_WE <= `LOW;
                n_Reset_FIFO <= `LOW;
                UART_tx__ON_OFF_reg <= `LOW;   
                end
        //---------// 
       ST_0 :     begin   // send String data to FIFO 
                    FIFO_Data_In <= (String[String_Counter] >> ((8*Chars)-Char_count)) ;
                    n_Reset_FIFO <= `HIGH;
                    FIFO_WE <= `LOW; 
                   end 
        //---------//    
       ST_1 :     begin
                    n_Reset_FIFO <= `HIGH;
                    FIFO_WE <= `LOW;
                   end 
        //---------//    
       ST_2 :     begin
                    Char_count <= Char_count+8;
                    n_Reset_FIFO <= `HIGH;
                    FIFO_WE <= `HIGH;
                    end 
        //---------// 
        ST_3 :     begin //  Prepare to send  Second  String data to FIFO 
                   String_Counter <= 1;
                    Char_count <= 8'd8; 
                     n_Reset_FIFO <= `HIGH;
                       FIFO_WE <= `LOW;
                     end 
        //---------//    
        ST_4 :    begin 
                   FIFO_Data_In <= (String[ STR_N ] >> ((8*Chars)-Char_count)) ;
                     n_Reset_FIFO <= `HIGH;
                       FIFO_WE <= `LOW;
                   end 
       //---------//    
        ST_5 :    begin 
                  n_Reset_FIFO <= `HIGH;
                   FIFO_WE <= `LOW;
                  end 
       //---------//    
        ST_6 :    begin 
                  Char_count <= Char_count+8;
                    n_Reset_FIFO <= `HIGH;
                       FIFO_WE <= `HIGH;
                        Zero_Flag <= `HIGH;
                  end  
        //---------// Send 3 0xFF
        ST_7 :    begin 
                  FIFO_Data_In<=8'hFF;
                   FIFO_WE <= `HIGH;
                    fin_FF_counter<=fin_FF_counter+1'b1;
                     Zero_Flag <= `LOW;
                  end 
        //---------//    
        ST_8 :    begin 
                    FIFO_WE <= `LOW; 
                  end         
        //---------//  
        ST_9 :    begin // Counting Data_Package
                   FIFO_WE <= `LOW; 
                   Data_Package_counter<=Data_Package_counter+1;
                   fin_FF_counter<=0;
                   Char_count <= 8'd8; 
                   String_Counter <= String_Counter+1; 
                   Data_Counter <= Data_Counter+1;
                   end       
        //---------//  
        ST_10 :    begin 
                    FIFO_WE <= `LOW;        
                   end     
         //---------//  
        ST_11 :    begin //Read from FIFO 
                   n_Reset_FIFO <= `HIGH;
                   FIFO_RE <= `HIGH; 
                   FIFO_WE <= `LOW;
                   fin_FF_counter<=0;
                   end         
        //---------//  
         ST_12 :    begin 
                    FIFO_RE <= `LOW;  
                   end     
        //---------//  
         ST_13 :    begin //Start UART transmission
                   UART_tx__ON_OFF_reg <= `HIGH; 
                   FIFO_RE <= `LOW;
                   end       
        //---------//
         ST_14 :   begin 
                   UART_tx__ON_OFF_reg <= `HIGH; 
                   FIFO_RE <= `LOW;                     
                   end       
        //---------//  
        ST_15 :   begin 
                   UART_tx__ON_OFF_reg <= `LOW; 
                   FIFO_RE <= `LOW;  
                   Data_Package_counter<=0;                   
                   end       
        //---------//  
         ST_16 :   begin 
                   UART_tx__ON_OFF_reg <= `LOW; 
                   FIFO_RE <= `LOW; 
                   Tr_done_reg = `HIGH; 
                   end       
        //---------//   
         ST_17 :   begin 
                   UART_tx__ON_OFF_reg <= `LOW; 
                   FIFO_RE <= `LOW;
                   Tr_done_reg = `LOW; 
                   end       
         //---------// 
         ST_18 : begin   /// zero flag  _No send DATA 
                   Char_count <= Char_count+8;
                   n_Reset_FIFO <= `HIGH;
                   FIFO_WE <= `LOW;
                   end 
          //---------//
          endcase
   end 
//-------------------------// 
assign Tr_done = Tr_done_reg ;
//-----------------------//
endmodule
