//`timescale 1ns / 1ps


//module clock_gating(
//                   input wr_en,
//                   input rd_en,
                  
//                   input interrupt,
//                   input clk,
//                   input rst,
                   
//                   output reg clk_en 
                    
//                   );
//always @(posedge clk or posedge rst)
//    begin
//        if(rst)
//            clk_en<=0;
//        else
//            clk_en<=wr_en|rd_en|interrupt ;
//    end
                     
                 
//endmodule
//If you use sequential logic  then there will be one cycle delay so using combinational logic

module clock_gating(
    input wr_en,
    input rd_en,
    input interrupt,
    output clk_en
);

assign clk_en = wr_en | rd_en | interrupt;

endmodule
