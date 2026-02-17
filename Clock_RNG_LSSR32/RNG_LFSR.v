`timescale 1ns / 1ps
`define Count_TIME 5
//---------------------//
module RNG_LFSR #(parameter Data_wide = 32 )( input Main_Clk , output  [Data_wide-1 :0] Out_RNG_DATA 
    );
//---------------------//
reg [Data_wide-1 :0] random_NUM , random_OUT;
reg[7:0] Rand_Count ;
wire FEED = random_NUM[31]^random_NUM[17]^random_NUM[13]^random_NUM[9]^random_NUM[5]^random_NUM[1];
//---------------------//
initial 
 begin 
 random_NUM = 32'd565257551;
 Rand_Count = 0 ;
 random_OUT = 32'hxx ;
 end
//---------------------//
always @ (posedge Main_Clk )
begin
random_NUM <= {random_NUM[Data_wide-2:0],FEED} ;
  Rand_Count <= Rand_Count+1'b1;
  if (Rand_Count == `Count_TIME)
    begin 
    random_OUT <= random_NUM;
	   Rand_Count <= 0 ;
		 end 
	 else 
	 random_OUT<=random_OUT;
end
//---------------------//
assign Out_RNG_DATA = random_OUT;
//---------------------//
endmodule
