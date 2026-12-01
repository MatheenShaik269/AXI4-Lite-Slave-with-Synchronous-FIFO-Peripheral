`timescale 1ns/1ps
module button_pulse(input wire clk,input wire rst,input wire button,output reg pulse);
 reg s0,s1;
 reg stable;
 reg [19:0] count;
 always @(posedge clk) begin
  if(rst) begin s0<=0;s1<=0;stable<=0;count<=0;pulse<=0;end
  else begin
   s0<=button;s1<=s0;pulse<=0;
   if(s1==stable) count<=0;
   else if(count==20'd999999) begin
    stable<=s1;count<=0;
    if(s1) pulse<=1;
   end else count<=count+1'b1;
  end
 end
endmodule
