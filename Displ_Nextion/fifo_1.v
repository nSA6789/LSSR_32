`timescale 1ns / 1ps
//`define HIGH 1'b1 
//`define LOW 1'b0 
`define WIDE 8 
`define DEPTH 64
`define FIFO_DEPTH 6
//-------------------------------//
module fifo_1(input Main_CLK ,n_Reset, input WE,RE ,input[`WIDE-1:0] Data_In ,
output reg [`WIDE-1:0]  Data_Out ,output   FIFO_Empty ,FIFO_Full ,output reg [`FIFO_DEPTH:0]wr_pointer,rd_pointer);
//-------//
reg[`WIDE-1:0] FIFO_buff [`DEPTH-1:0] ;
//reg[3:0]wr_pointer ,rd_pointer;
//integer wr_pointer ,rd_pointer;
//-------//
initial
 begin 
 Data_Out = `WIDE'hxx ;
 wr_pointer = 1'b0 ;
 rd_pointer = 1'b0 ;
 end 
//-------//
always @(posedge Main_CLK or negedge n_Reset  )
 begin
 if (!n_Reset )
   begin
    Data_Out <= `WIDE'hxx ;
    wr_pointer <= 1'b0 ;
    rd_pointer <= 1'b0 ;
    
   end
 else 
 //-------//
 begin
 
 
 case ({WE,RE,FIFO_Empty,FIFO_Full})
  //Write 
 4'b1000 , 4'b1010 : begin
                     FIFO_buff[wr_pointer[`FIFO_DEPTH-1:0]]<= Data_In ;
                     wr_pointer <= wr_pointer +1 ;
                     end
  //Read                    
 4'b0100 , 4'b0101 : begin
                     Data_Out<= FIFO_buff[rd_pointer[`FIFO_DEPTH-1:0]];
                     rd_pointer<= rd_pointer+1 ;
                     end
  //Other                    
  default :   begin                   
              //  Data_Out<= `WIDE'hxx ;   
                Data_Out<= Data_Out ; 
               end
                   
                    
  endcase 
  //-------// 
  end
 end
//------------------//
assign FIFO_Empty =(rd_pointer == wr_pointer  );
assign FIFO_Full = (rd_pointer == {~wr_pointer[`FIFO_DEPTH],wr_pointer[`FIFO_DEPTH-1:0]});
//------------------//
endmodule
