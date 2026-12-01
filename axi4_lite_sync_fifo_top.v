`timescale 1ns / 1ps 

module axi4_lite_sync_fifo_top #(
    parameter FIFO_DEPTH = 8,
    parameter DATA_WIDTH = 32,      // FIFO is 32-bit
    parameter ADDR_WIDTH = 5        // AXI address width
)(
    input clk,
    input rst,

    // AXI WRITE ADDRESS CHANNEL
    input  [ADDR_WIDTH-1:0] awaddr,
    input  awvalid,
    output awready,

    // AXI WRITE DATA CHANNEL
    input  [31:0] wdata,
    input  wvalid,
    output wready,

    // AXI WRITE RESPONSE
    input  bready,
    output bvalid,

    // AXI READ ADDRESS CHANNEL
    input  [ADDR_WIDTH-1:0] araddr,
    input  arvalid,
    output arready,

    // AXI READ DATA CHANNEL
    input  rready,
    output [31:0] rdata,
    output rvalid
);

//////////////////////////////////////////////////////////////
// INTERNAL SIGNALS
//////////////////////////////////////////////////////////////

// Control signals
wire w_req, r_req;
wire sleep_req;
wire clear_overflow, clear_underflow;
wire [3:0] threshold_high, threshold_low;

// FIFO status
wire full, empty;
wire [3:0] level;


wire overflow_flag, underflow_flag;

// Engine outputs
wire fifo_wr_en, fifo_rd_en;
wire interrupt;
wire almost_full, almost_empty;

// Gating
wire clk_en;
wire power_en;

// FIFO data
wire [DATA_WIDTH-1:0] fifo_data_in;
wire [DATA_WIDTH-1:0] fifo_data_out;

//////////////////////////////////////////////////////////////
// AXI REGISTER FILE
//////////////////////////////////////////////////////////////

axi4_lite_inter_reg_file  reg_file (
    .clk(clk),
    .rst(rst),

    .awaddr(awaddr),
    .awvalid(awvalid),
    .awready(awready),

    .wdata(wdata),
    .wvalid(wvalid),
    .wready(wready),

    .bready(bready),
    .bvalid(bvalid),

    .araddr(araddr),
    .arvalid(arvalid),
    .arready(arready),

    .rready(rready),
    .rdata(rdata),
    .rvalid(rvalid),

    .w_req(w_req),
    .r_req(r_req),
    .sleep_req(sleep_req),
    .clear_overflow(clear_overflow),
    .clear_underflow(clear_underflow),
    .threshold_high(threshold_high),
    .threshold_low(threshold_low),

    .fifo_data_in(fifo_data_in),
    .fifo_data_out(fifo_data_out),

    .full(full),
    .empty(empty),
    .level(level),
    .overflow_flag(overflow_flag),
    .underflow_flag(underflow_flag)
);

//////////////////////////////////////////////////////////////
// CONTROL & STATUS ENGINE
//////////////////////////////////////////////////////////////

ctrl_status_engine #(
    .DEPTH(FIFO_DEPTH)
) ctrl (
    .clk(clk),
    .rst(rst),

    .wr_req(w_req),
    .rd_req(r_req),

    .level(level),
    .threshold_high(threshold_high),
    .threshold_low(threshold_low),

    .full(full),
    .empty(empty),

    .overflow_flag(overflow_flag),    
    .underflow_flag(underflow_flag),   

    .fifo_wr_en(fifo_wr_en),
    .fifo_rd_en(fifo_rd_en),
    .interrupt(interrupt),
    .almost_full(almost_full),
    .almost_empty(almost_empty)
);

//////////////////////////////////////////////////////////////
// CLOCK GATING
//////////////////////////////////////////////////////////////

clock_gating clk_gate (
    .wr_en(fifo_wr_en),
    .rd_en(fifo_rd_en),
    .interrupt(interrupt),
    .clk_en(clk_en)
);

//////////////////////////////////////////////////////////////
// POWER GATING
//////////////////////////////////////////////////////////////

power_gating pwr_gate (
    .sleep_req(sleep_req),
    .power_en(power_en)
    //.wr_en(fifo_wr_en),
    //.rd_en(fifo_rd_en),
    //.interrupt(interrupt),
    //.empty(empty)
);

//////////////////////////////////////////////////////////////
// FIFO CORE
//////////////////////////////////////////////////////////////

fifo_sync_core #(
    .fifo_depth(FIFO_DEPTH),
    .data_width(DATA_WIDTH)
) fifo (
    .clk(clk),
    .rst(rst),

    .clk_en(clk_en),
    .power_en(power_en),

    .fifo_wr_en(fifo_wr_en),
    .fifo_rd_en(fifo_rd_en),

    .clear_overflow(clear_overflow),
    .clear_underflow(clear_underflow),

    .data_in(fifo_data_in),
    .data_out(fifo_data_out),

    .full(full),
    .empty(empty),
    .level(level),

    .overflow(overflow_flag),  
    .underflow(underflow_flag)     
);

endmodule











