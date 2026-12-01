`timescale 1ns/1ps
// Master for the simplified AXI-like slave below; AWVALID and WVALID together.
module axi_simple_master(
 input wire clk,rst,req,write_en,input wire [4:0] addr,input wire [31:0] data,
 output wire busy,output reg done,output reg [31:0] read_data,
 output reg [4:0] awaddr,output reg awvalid,input wire awready,
 output reg [31:0] wdata,output reg wvalid,input wire wready,
 output wire bready,input wire bvalid,
 output reg [4:0] araddr,output reg arvalid,input wire arready,
 output wire rready,input wire [31:0] rdata,input wire rvalid);
 reg [2:0] state;
 localparam IDLE=0,WR_SEND=1,WR_WAIT=2,RD_SEND=3,RD_WAIT=4;
 assign busy=(state!=IDLE);
 assign bready=1'b1;
 assign rready=1'b1;
 always @(posedge clk) begin
  if(rst) begin state<=IDLE;done<=0;read_data<=0;
   awaddr<=0;awvalid<=0;wdata<=0;wvalid<=0;araddr<=0;arvalid<=0;end
  else begin
   done<=0;
   case(state)
    IDLE: if(req) begin
     if(write_en) begin awaddr<=addr;wdata<=data;awvalid<=1;wvalid<=1;state<=WR_SEND;end
     else begin araddr<=addr;arvalid<=1;state<=RD_SEND;end
    end
    WR_SEND: begin
     // The bundled slave accepts AW and W simultaneously on a clock edge.
     awvalid<=0;wvalid<=0;state<=WR_WAIT;
    end
    WR_WAIT: begin done<=1;state<=IDLE;end
    RD_SEND: begin arvalid<=0;state<=RD_WAIT;end
    RD_WAIT: if(rvalid) begin read_data<=rdata;done<=1;state<=IDLE;end
    default:state<=IDLE;
   endcase
  end
 end
endmodule
