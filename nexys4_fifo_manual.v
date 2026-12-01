`timescale 1ns/1ps
// Nexys A7-100T manual-only board interface for the user's simplified AXI-like FIFO.
module nexys4_fifo_manual(
 input wire clk, input wire btnCpuReset, input wire [15:0] sw,
 input wire btnC,btnU,btnD,btnL,btnR,
 output wire [15:0] led, output wire [6:0] seg,
 output wire [7:0] an, output wire dp
);
 wire rst=~btnCpuReset; // Nexys A7 CPU_RESETN is active-low
 wire pc,pu,pd,pl,pr;
 button_pulse bc(.clk(clk),.rst(rst),.button(btnC),.pulse(pc));
 button_pulse bu(.clk(clk),.rst(rst),.button(btnU),.pulse(pu));
 button_pulse bd(.clk(clk),.rst(rst),.button(btnD),.pulse(pd));
 button_pulse bl(.clk(clk),.rst(rst),.button(btnL),.pulse(pl));
 button_pulse br(.clk(clk),.rst(rst),.button(btnR),.pulse(pr));

 reg [4:0] selected_addr;
 reg [31:0] entry_data, display_data;
 reg req,write_en;
 reg [4:0] req_addr;
 reg [31:0] req_data;
 reg last_read, last_write, invalid_write;
 wire busy,done;
 wire [31:0] read_data;
 wire [4:0] awaddr,araddr;
 wire awvalid,awready,wvalid,wready,bready,bvalid,arvalid,arready,rready,rvalid;
 wire [31:0] wdata,rdata;

 axi_simple_master master(.clk(clk),.rst(rst),.req(req),.write_en(write_en),
 .addr(req_addr),.data(req_data),.busy(busy),.done(done),.read_data(read_data),
 .awaddr(awaddr),.awvalid(awvalid),.awready(awready),
 .wdata(wdata),.wvalid(wvalid),.wready(wready),.bready(bready),.bvalid(bvalid),
 .araddr(araddr),.arvalid(arvalid),.arready(arready),
 .rready(rready),.rdata(rdata),.rvalid(rvalid));

 axi4_lite_sync_fifo_top #(.FIFO_DEPTH(8),.DATA_WIDTH(32),.ADDR_WIDTH(5)) dut(
 .clk(clk),.rst(rst),.awaddr(awaddr),.awvalid(awvalid),.awready(awready),
 .wdata(wdata),.wvalid(wvalid),.wready(wready),.bready(bready),.bvalid(bvalid),
 .araddr(araddr),.arvalid(arvalid),.arready(arready),.rready(rready),.rdata(rdata),.rvalid(rvalid));

 // Each press captures the full 16-bit switch word; all 16 switches remain usable.
 // The display shows selected address, assembled entry data, or AXI read result.
 always @(posedge clk) begin
  if(rst) begin
   selected_addr<=0;entry_data<=0;display_data<=0;
   req<=0;write_en<=0;req_addr<=0;req_data<=0;
   last_read<=0;last_write<=0;invalid_write<=0;
  end else begin
   req<=0;
   if(pl) begin entry_data[15:0]<=sw;display_data<={entry_data[31:16],sw};end
   if(pr) begin entry_data[31:16]<=sw;display_data<={sw,entry_data[15:0]};end
   if(pc) begin selected_addr<=sw[4:0];display_data<={27'b0,sw[4:0]};end
   if(!busy && !req && (pu || pd)) begin
    if(pu && (selected_addr==5'h04 || selected_addr==5'h08)) begin
     invalid_write<=1; // read-only STATUS and LEVEL
    end else begin
     invalid_write<=0;
     req<=1;write_en<=pu;req_addr<=selected_addr;req_data<=entry_data;
     last_read<=pd;last_write<=pu;
    end
   end
   if(done && last_read) display_data<=read_data;
   // For a write, retain the entry_data display (not a verified readback).
  end
 end
 hex_display display(.clk(clk),.value(display_data),.seg(seg),.an(an),.dp(dp));
 // LED[4:0] selected AXI address; LED5 busy; LED6 last action read;
 // LED7 last action write; LED8 invalid write to read-only register.
 // LED15:9 mirror entry_data[6:0] for a quick visual sanity check.
 assign led={entry_data[6:0],invalid_write,last_write,last_read,busy,selected_addr};
endmodule
