`timescale 1ns/1ps

/*
Group: Timid Testers
Members:
Atharva Sharma: 1233772971
Rohan: 1216551999
Spoorthi Honnavara :1233193990
Lakshmi Sowjanya : 1233725235
Gayathri Nekkanti : 1233812985
*/

`include "emacros.vh"


`define SET_WRITE(addr,val,bytes,cs)   \
   rw_ <= 1'b0;                     \
   chip_select <= cs;               \
   byte_en <= bytes;                \
   address <= addr;                 \
   data_in <= val;

`define SET_READ(addr,cs)           \
   rw_ <= 1'b1;                     \
   chip_select <= cs;               \
   byte_en <= 2'b00;                \
   address <= addr;                 \
   data_in <= 16'h0;

`define CLEAR_BUS                   \
   chip_select    <= 1'b0;          \
   address        <= 7'h0;          \
   byte_en        <= 2'h0;          \
   rw_            <= 1'b1;          \
   data_in        <= 16'h0;

`define CLEAR_ALL                   \
   export_disable <= 1'b0;          \
   maroon         <= 1'b0;          \
   gold           <= 1'b0;          \
   `CLEAR_BUS

`define CHECK_VAL(val)              \
   if ( data_out != val )           \
       $display("bad read, got %h but expected %h at %t",data_out,val,$time());

`define CHECK_RW(addr,wval,rval,bytes,cs)    \
   `WRITE_REG(addr,wval,bytes,cs)            \
   `READ_REG(addr,rval,cs)

`define CHIP_RESET                  \
   wait( clk == 1'b0 );             \
   rst_b <= 1'b0;                   \
   wait( clk == 1'b1 );             \
   rst_b <= 1'b1;

module top_verichip ();

logic clk;                       // system clock
logic rst_b;                     // chip reset
logic export_disable;            // disable features
logic interrupt_1;               // first interrupt
logic interrupt_2;               // second interrupt

logic maroon;                    // maroon state machine input
logic gold;                      // gold state machine input

logic chip_select;               // target of r/w
logic [6:0] address;             // address bus
logic [1:0] byte_en;             // write byte enables
logic       rw_;                 // read/write
logic [15:0] data_in;            // input data bus

logic [15:0] data_out;           // output data bus

logic [15:0] data_read; // Variable to store read values

localparam VCHIP_VER_ADDR       = 7'h00;
localparam VCHIP_STA_ADDR       = 7'h04;
localparam VCHIP_CMD_ADDR       = 7'h08;
localparam VCHIP_CON_ADDR       = 7'h0C;
localparam VCHIP_ALU_LEFT_ADDR  = 7'h10;
localparam VCHIP_ALU_RIGHT_ADDR = 7'h14;
localparam VCHIP_ALU_OUT_ADDR   = 7'h18;

localparam VCHIP_ALU_VALID = 16'h8000;
localparam VCHIP_ALU_ADD   = 16'h0001;
localparam VCHIP_ALU_SUB   = 16'h0002;
localparam VCHIP_ALU_MVL   = 16'h0003;
localparam VCHIP_ALU_MVR   = 16'h0004;
localparam VCHIP_ALU_SWA   = 16'h0005;
localparam VCHIP_ALU_SHL   = 16'h0006;
localparam VCHIP_ALU_SHR   = 16'h0007;

initial
begin
   clk <= 1'b0;
   while ( 1 )
   begin
      #5 clk <= 1'b1;
      #5 clk <= 1'b0;
   end
  

end

initial
begin
   `CLEAR_ALL
//RESET STATE

   `CHIP_RESET
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAB56, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h0000, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h5555, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)

//NORMAL STATE
   `CHANGE_STATE_RESET_NORMAL
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAB56, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h0000, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h5555, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)

//ERROR STATE
   `CHANGE_STATE_NORMAL_ERROR
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h0000, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h5555, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)

//EXP_VIO_STATE
   `CHANGE_STATE_ERROR_NORMAL
   `CHANGE_STATE_NORMAL_EXP_VIO
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h0000, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h5555, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)

   `CHIP_RESET
//BYTE ENABLE
   `CHANGE_STATE_RESET_NORMAL
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b00, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b01, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h5555, 2'b10, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)

//ALIAS
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b00, 1'b0)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h3456, 2'b01, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b0)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(7'h50, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(VCHIP_ALU_LEFT_ADDR, data_read)
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   `READ_REG(7'h50, data_read, 1'b1)         // Read back value from ALU left register
   `DISPLAY_READ_VALUE(7'h50, data_read)


   // YOUR STIMULUS GOES HERE!

   #5 $finish;
end // initial begin

verichip verichip (.clk           ( clk            ),    // system clock
                   .rst_b         ( rst_b          ),    // chip reset
                   .export_disable( export_disable ),    // disable features
                   .interrupt_1   ( interrupt_1    ),    // first interrupt
                   .interrupt_2   ( interrupt_2    ),    // second interrupt

                   .maroon        ( maroon         ),    // maroon state machine input
                   .gold          ( gold           ),    // gold state machine input

                   .chip_select   ( chip_select    ),    // target of r/w
                   .address       ( address        ),    // address bus
                   .byte_en       ( byte_en        ),    // write byte enables
                   .rw_           ( rw_            ),    // read/write
                   .data_in       ( data_in        ),    // data bus

                   .data_out      ( data_out       ) );  // output data bus


endmodule


