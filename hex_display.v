`timescale 1ns/1ps
// Nexys A7: seg[6:0]={a,b,c,d,e,f,g}, active-low; an active-low.
module hex_display(input wire clk,input wire [31:0] value,
 output reg [6:0] seg,output reg [7:0] an,output wire dp);
 reg [17:0] refresh=0;
 wire [2:0] digit=refresh[17:15];
 reg [3:0] nibble;
 reg [6:0] pattern;
 assign dp=1'b1;
 always @(posedge clk) refresh<=refresh+1'b1;
 always @* begin
  case(digit)
   0:nibble=value[3:0];1:nibble=value[7:4];
   2:nibble=value[11:8];3:nibble=value[15:12];
   4:nibble=value[19:16];5:nibble=value[23:20];
   6:nibble=value[27:24];7:nibble=value[31:28];
  endcase
  case(nibble)
   4'h0:pattern=7'b0000001;4'h1:pattern=7'b1001111;
   4'h2:pattern=7'b0010010;4'h3:pattern=7'b0000110;
   4'h4:pattern=7'b1001100;4'h5:pattern=7'b0100100;
   4'h6:pattern=7'b0100000;4'h7:pattern=7'b0001111;
   4'h8:pattern=7'b0000000;4'h9:pattern=7'b0000100;
   4'hA:pattern=7'b0001000;4'hB:pattern=7'b1100000;
   4'hC:pattern=7'b0110001;4'hD:pattern=7'b1000010;
   4'hE:pattern=7'b0110000;default:pattern=7'b0111000;
  endcase
  an=8'hff;seg=7'b1111111;
  if(refresh[14:0]>=32) begin an[digit]=1'b0;seg=pattern;end
 end
endmodule
