`timescale 1ns / 1ps


module power_gating(
                   //input wr_en,
                   //input rd_en,
                   input sleep_req,
                   //input interrupt,
                   //input empty,
                   //input clk,
                   //input rst,
                   
                   output  power_en 
                    
                   );

 assign power_en=~sleep_req;                    
                 
endmodule










//`timescale 1ns / 1ps


//module power_gating(
//                   input wr_en,
//                   input rd_en,
//                   input sleep_req,
//                   input interrupt,
//                   input empty,
//                   //input clk,
//                   //input rst,
                   
//                   output  power_en 
                    
//                   );

// assign power_en=~sleep_req | ~empty | wr_en | rd_en | interrupt;                    
                 
//endmodule
