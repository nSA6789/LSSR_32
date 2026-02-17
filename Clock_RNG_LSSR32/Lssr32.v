`timescale 1ns / 1ps
//-----------------------//
`define HIGH 1'b1 
`define LOW 1'b0 
`define State_Wide 4
//-----------------------//
module LssR32( input Mem_CLK ,n_Reset ,inout [31:0] data , output  [16:0] addr , output HA_0,output LA_0,
output [7:0] n_CS,output n_WE,n_OE,n_LB,n_UB,
//---------------//
inout[31:0] data_buff, input[17:0] addr_buff, input[2:0] Block_Num ,input R_or_W , output Busy_flag , Done_Flag          
    );
//-----------------------//
reg [31:0] data_reg;
reg [16:0] addr_reg;
reg HA_0_reg,LA_0_reg; 
reg [7:0] n_CS_reg; 
reg n_WE_reg,n_OE_reg,n_LB_reg,n_UB_reg;
reg WR_READ_EN ; 
reg WR_READ_EN_data_buff ; 
//---------------//
reg [31:0] data_buff_reg ;
reg [2:0] Block_Num_reg ; 
reg R_or_W_reg,Busy_flag_reg,Done_Flag_reg ; 
//-----------------------//
//1 block - n_CS = hEE
//2 block - n_CS = hDD
//3 block - n_CS = hBB 
//4 block - n_CS = h77
//-----------------------//
localparam[`State_Wide-1:0] IDLE=0,START=1,WRITE_ST_1=2,WRITE_ST_2=3,WRITE_ST_3=4,STOP_WR_1=5,STOP_WR_2=6,
                           READ_ST_1=7,READ_ST_2=8,READ_ST_3=9,STOP_READ=10;
reg [`State_Wide-1:0]Current_State,Next_State;
//-----------------------//
initial 
  begin 
  data_reg = 32'h00 ;
  data_buff_reg = 0;
  addr_reg = 17'h00 ;
  n_CS_reg = 8'hFF ;
  n_WE_reg = `HIGH ;
  n_OE_reg = `HIGH ;
  n_LB_reg = `HIGH ;
  n_UB_reg = `HIGH ;
  WR_READ_EN = 1'b1;
  Current_State = 0; 
  HA_0_reg = 0 ;
  LA_0_reg = 0 ;
  R_or_W_reg = 0;
  Busy_flag_reg = 0 ;
  Done_Flag_reg = 1 ;
  Block_Num_reg = 0;
  WR_READ_EN_data_buff = 1;
  end 
//---------------------------------------------//
always @ ( posedge Mem_CLK or negedge n_Reset ) 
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
      IDLE :     begin
		           Next_State = START  ; 
					  end 
      //---------//	
		START :    begin
		           if (!R_or_W_reg)  Next_State = READ_ST_1; 
					    else  Next_State = WRITE_ST_1; 
		           end 
      //---------//	
	   WRITE_ST_1 :begin
		           Next_State = WRITE_ST_2 ;  
					  end 
      //---------//	
		WRITE_ST_2 :begin
		           Next_State = WRITE_ST_3 ;
		           end 
      //---------//	
	   WRITE_ST_3 :begin
                 Next_State = STOP_WR_1;	 
                 end 
		//---------//	
		STOP_WR_1 :begin
		           Next_State = STOP_WR_2; 
					  end 
		//---------//	
	   STOP_WR_2 :  begin
		           Next_State = IDLE; 
					  end 
		//---------//		
      READ_ST_1 :begin
		           Next_State = READ_ST_2; 
					  end 
		//---------//		
		READ_ST_2 :begin
		           Next_State = READ_ST_3;
					  end 
      //---------//	
      READ_ST_3 :begin
		           Next_State = STOP_READ ;
		           end 
      //---------//	
		STOP_READ :begin
		           Next_State = IDLE ;
		           end 
     //---------//	
  default: Next_State = IDLE ;
	 endcase
	end 
//-------------------------// 
always @ ( posedge Mem_CLK or negedge n_Reset ) 
	begin
	
	if  (!n_Reset) 
	begin
//---------//	
   data_reg <= 32'h00;
	n_WE_reg <= `HIGH;
   n_OE_reg <= `HIGH;
   n_LB_reg <= `HIGH;
   n_UB_reg <= `HIGH;
   WR_READ_EN <= 1'b1;
   addr_reg <= 18'h00 ;
	Busy_flag_reg <= 0 ;
   Done_Flag_reg <= 1 ;
//---------//
    end	
	else 
 	begin
//---------//	
	case (Current_State)
     //---------//	
      IDLE :     begin
		           data_reg <= 32'h00;
					  data_buff_reg<= 0;
					  HA_0_reg <= 0 ;
                 LA_0_reg <= 0 ;
					  addr_reg<=17'h00 ;
					  n_CS_reg <= 8'hFF;
                 n_WE_reg <= `HIGH;
                 n_OE_reg <= `HIGH;
                 n_LB_reg <= `HIGH;
                 n_UB_reg <= `HIGH;
					  WR_READ_EN <= 1'b1;
					  R_or_W_reg <= R_or_W;
					  Busy_flag_reg <= 0 ;
                 Done_Flag_reg <= 1 ;
					  Block_Num_reg <= Block_Num;
					  WR_READ_EN_data_buff <= 1;
					  end 
     //---------//
      START :    begin
                 Busy_flag_reg <= 1 ;
					  data_buff_reg <= 0;
					  Done_Flag_reg <= 0 ;
					  R_or_W_reg <= R_or_W;
					  data_reg <= 32'h00;
					  HA_0_reg <= 0 ;
                 LA_0_reg <= 0 ;
					  addr_reg <= addr_buff[16:1];
					  HA_0_reg <= addr_buff[0] ;
                 LA_0_reg <= addr_buff[0] ;
					  n_CS_reg <= 8'hFF;
                 n_WE_reg <= `HIGH;
                 n_OE_reg <= `HIGH;
                 n_LB_reg <= `HIGH;
                 n_UB_reg <= `HIGH;
					  WR_READ_EN <= 1;
					  WR_READ_EN_data_buff <= 1;
					  Block_Num_reg <= Block_Num;
				     end
	  //---------//
	   WRITE_ST_1 :begin
		           WR_READ_EN <= 1;
					  WR_READ_EN_data_buff <= 0;
					  if (Block_Num_reg == 0 ) n_CS_reg <= 8'hEE;
					   else if (Block_Num_reg == 1) n_CS_reg <= 8'hDD;
					    else if (Block_Num_reg == 2) n_CS_reg <= 8'hBB;
						   else if (Block_Num_reg == 3) n_CS_reg <= 8'h77;
							 else n_CS_reg <= 8'hEE; 
					  end 
      //---------//	
		WRITE_ST_2 :begin
		           n_WE_reg <= `LOW;
					  n_LB_reg <= `LOW;
                 n_UB_reg <= `LOW;
		           end 
      //---------//	
	   WRITE_ST_3 :begin
                 data_reg <= data_buff;
                 end 
		//---------//	
		STOP_WR_1 :begin
		           n_OE_reg <= `HIGH;
		           n_CS_reg <= 8'hFF;
					  n_WE_reg <= `HIGH;
					  n_LB_reg <= `HIGH;
                 n_UB_reg <= `HIGH;
					  data_reg <= data_buff;
					  end 
     //---------//		
      STOP_WR_2 : begin
		           data_reg <= 32'h00;
					  Busy_flag_reg <= 0 ;
                 Done_Flag_reg <= 1 ;
					  end 
		//---------//		
      READ_ST_1 :begin
		           if (Block_Num_reg == 0 ) n_CS_reg <= 8'hEE;
					   else if (Block_Num_reg == 1) n_CS_reg <= 8'hDD;
					    else if (Block_Num_reg == 2) n_CS_reg <= 8'hBB;
						   else if (Block_Num_reg == 3) n_CS_reg <= 8'h77;
							 else n_CS_reg <= 8'hEE; 
		           end 
		//---------//	
       READ_ST_2 :begin
		           n_OE_reg <= `LOW;
					  n_LB_reg <= `LOW;
                 n_UB_reg <= `LOW;
					  WR_READ_EN <= 1'b0;
					  WR_READ_EN_data_buff <= 1;
					  end 
      //---------//	
       READ_ST_3 :begin
		           data_buff_reg<=data; //????
					   end 
      //---------//	
       STOP_READ :begin
		           n_LB_reg <= `HIGH;
                 n_UB_reg <= `HIGH;
		           n_OE_reg <= `HIGH;
					  n_CS_reg <= 8'hFF;
					  data_buff_reg<=data;
					  Busy_flag_reg <= 0 ;
                 Done_Flag_reg <= 1 ;
					  end 
      //---------//	
		endcase 
    end	
end
//-----------------------//
assign HA_0 = HA_0_reg;
assign LA_0 = LA_0_reg;
assign addr = addr_reg;
assign data = (WR_READ_EN)?data_reg:32'hzz; 
assign n_CS = n_CS_reg ;
assign n_WE = n_WE_reg ;
assign n_OE = n_OE_reg ;
assign n_LB = n_LB_reg ;
assign n_UB = n_UB_reg ;
//----------//
assign Busy_flag = Busy_flag_reg;
assign Done_Flag = Done_Flag_reg; 
assign data_buff =(WR_READ_EN_data_buff)?data_buff_reg:32'hzz;
//-----------------------//
endmodule


