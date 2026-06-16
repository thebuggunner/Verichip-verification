/*
Timid Testers
Atharva Sharma: 1233772971
*/

`timescale 1ns/1ps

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

//Macro to print the name of the register when given a 7bit input
`define DISPLAY_REG_NAME(addr) \
    case (addr) \
        7'h00: $display("Register: Version"); \
        7'h04: $display("Register: Status"); \
        7'h08: $display("Register: Command"); \
        7'h0C: $display("Register: Configuration"); \
        7'h10: $display("Register: ALU_LEFT"); \
        7'h14: $display("Register: ALU_RIGHT"); \
        7'h18: $display("Register: ALU_OUT"); \
        default: $display("Unknown Register: 0x%h", addr); \
    endcase


module top_verichip7 ();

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

integer i; 


logic [6:0] reg_addresses [7:0]; // Store all register addresses
logic [6:0] seed;
logic [6:0] limit;
logic [6:0]rand_addr;
logic [15:0]testvalues[0:3];
logic [6:0]reg_addresses_alias [0:6];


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

// Array of register addresses 


initial begin
    reg_addresses[0] = VCHIP_ALU_LEFT_ADDR;
    reg_addresses[1] = VCHIP_ALU_RIGHT_ADDR;
    reg_addresses[2] = VCHIP_VER_ADDR;
    reg_addresses[3] = VCHIP_STA_ADDR;
    reg_addresses[4] = VCHIP_CMD_ADDR;
    reg_addresses[5] = VCHIP_CON_ADDR;
    reg_addresses[6] = VCHIP_ALU_OUT_ADDR;
    testvalues[0] = 16'h0000;
    testvalues[1] = 16'hAAAA;
    testvalues[2] = 16'hFFFF;
    testvalues[3] = 16'h5555;
    seed=6;
    limit=7;
    reg_addresses_alias[0] = 7'h50;
    reg_addresses_alias[1] = 7'h54;
    reg_addresses_alias[2] = 7'h40;
    reg_addresses_alias[3] = 7'h44;
    reg_addresses_alias[4] = 7'h48;
    reg_addresses_alias[5] = 7'h4C;
    reg_addresses_alias[6] = 7'h58;
end

initial
begin
   clk <= 1'b0;
   while ( 1 )
   begin
      #5 clk <= 1'b1;
      #5 clk <= 1'b0;
   end
end
// RESET STATE

initial
begin
   `CLEAR_ALL
   `CHIP_RESET

//Iterateing through each register to perform Read and Write operations in Reset State
 
$display("Testing in RESET STATE");

for (int i = 0; i < 7; i++) begin
       $display("");
       `DISPLAY_REG_NAME(reg_addresses[i])
        
        $display("Writing 0xAB56 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hAB56, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
      
        $display("Writing 0x0000 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'h0000, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
       
        $display("Writing 0xAAAA into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
          
        $display("Writing 0x5555 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'h5555, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
      
        $display("Writing 0xFFFF into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
       
end
// NORMAL STATE TEST

begin
   rand_addr= $urandom(seed);
   `CLEAR_ALL
   `CHIP_RESET
   
   // NORMAL STATE
   `CHANGE_STATE_RESET_NORMAL

   $display("");
   $display("");
   $display("");
   $display("Testing for register in normal state");


       for (int i = 0; i < 7; i++) 
       begin
       $display("");
       `DISPLAY_REG_NAME(reg_addresses[i])

        // Test 1: Write and Read 0xAAAA
        $display("Writing 0xAB56 into the register in Normal State");
        `WRITE_REG(reg_addresses[i], 16'hAB56, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);
	

        // Test 2: Write and Read 0x0000
        $display("Writing 0x0000 into the register in Normal State");
        `WRITE_REG(reg_addresses[i], 16'h0000, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);

        // Test 3: Write and Read 0x5555
        $display("Writing 0x5555 into the register in Normal State");
        `WRITE_REG(reg_addresses[i], 16'h5555, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);

        // Test 4: Write and Read 0xAAAA Again
        $display("Writing 0xAAAA into the register in Normal State");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);
	`CHIP_RESET
	`CHANGE_STATE_RESET_NORMAL

        // Test 5: Write and Read 0xFFFF
        $display("Writing 0xFFFF into the register in Normal State");
        `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);
        `CHIP_RESET
	`CHANGE_STATE_RESET_NORMAL
         end

//EXPORT VIOLATION STATE

begin
   rand_addr= $urandom(seed);
   `CLEAR_ALL
   `CHIP_RESET
   `CHANGE_STATE_RESET_NORMAL
   `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD

// Iterate through each register and perform operations


$display("");
$display("");
$display("");
$display("Testing in EXPORT VIOLATION STATE");

for (int i = 0; i < 7; i = i + 1) begin
        rand_addr=$urandom();
        $display("");
        `DISPLAY_REG_NAME(reg_addresses[i])

         $display("writing 0xAAAA");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
        `READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

        $display("writing 0x0000");
        `WRITE_REG(reg_addresses[i], 16'h0000, 2'b11, 1'b1)  // Write test value to ALU left register
        `READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

        $display("writing 0x5555");
        `WRITE_REG(reg_addresses[i], 16'h5555, 2'b11, 1'b1)  // Write test value to ALU left register
        `READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

         $display("writing 0xAAAA");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
        `READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)


        $display("writing 0xFFFF");
        `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
        `READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

end

// ERROR STATE

begin
   rand_addr= $urandom(seed);
   `CLEAR_ALL
   `CHIP_RESET
   
   // Error STATE
   `CHANGE_STATE_RESET_NORMAL
   `CHANGE_STATE_NORMAL_ERROR

   $display("");
   $display("");
   $display("");
   $display("Testing for register in Error state");

       for (int i = 0; i < 7; i++)
       begin
       $display("");
       `DISPLAY_REG_NAME(reg_addresses[i])

        // Test 1: Write and Read 0xAAAA
        $display("Writing 0xAB56 into the register in Error State");
        `WRITE_REG(reg_addresses[i], 16'hAB56, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);


        // Test 2: Write and Read 0x0000
        $display("Writing 0x0000 into the register in Error State");
        `WRITE_REG(reg_addresses[i], 16'h0000, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);

        // Test 3: Write and Read 0x5555
        $display("Writing 0x5555 into the register in Error State");
        `WRITE_REG(reg_addresses[i], 16'h5555, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);

        // Test 4: Write and Read 0xAAAA Again
        $display("Writing 0xAAAA into the register in Error State");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);


        // Test 5: Write and Read 0xFFFF
        $display("Writing 0xFFFF into the register in Error State");
        `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b11, 1'b1);
        `READ_REG(reg_addresses[i], data_read, 1'b1);
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read);
         end


//INTERRUPTS CLEAR in all states

begin
   rand_addr= $urandom(seed);
   `CLEAR_ALL
   `CHIP_RESET
   
//NORMAL STATE
   `CHANGE_STATE_RESET_NORMAL
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
	$display("");
	$display("");
	$display("");

//Clearing interrupts in the Status register
$display("");
$display("");
$display("Clearing interrupts in the Status register");
$display("");
//Clearing interrupts in Error state
    `CHANGE_STATE_NORMAL_ERROR
    `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
     $display("Writing 0x0100 into the register in Error state");
    `WRITE_REG(VCHIP_STA_ADDR, 16'h0100, 2'b10, 1'b1)
     #10;
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

$display("");
$display("State transition Error to Reset to normal");
     `CHIP_RESET
     `WRITE_REG(VCHIP_STA_ADDR, 16'h0100, 2'b10, 1'b1)
     #5;
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
$display("");
     `CHANGE_STATE_RESET_NORMAL
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
#10;
$display("");

$display("State transition Normal to Error");
     `CHANGE_STATE_NORMAL_ERROR_OVRFLOW
     #5;
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
     #5;
$display("");
$display("State transition Error to normal");
     `CHANGE_STATE_ERROR_NORMAL
//Clearing interrupts when in normal state but interrupts were not cleared in Error state
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
     $display("Writing 0x0100 into the register in Normal state when interrupts not cleared in Error state");
    `WRITE_REG(VCHIP_STA_ADDR, 16'h0100, 2'b10, 1'b1)
     #10;
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
        $display("");
	$display("");
$display("State transition Normal to Exp_vio");
//Exp_vio through bad Command
      `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
      $display("Writing 0x0200 into the register in Exp_Vio state when Statusregister reads 0x0208");
      `WRITE_REG(VCHIP_STA_ADDR, 16'h0200, 2'b10, 1'b1)
      #10;
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
       #5;
      `CHIP_RESET
      `CHANGE_STATE_RESET_NORMAL
$display("");
$display("");

//Overflow in Exp_vio1
        `CHANGE_STATE_NORMAL_EXP_VIO_OVRFLW
//REading status register after ALU operation
       $display("Reading Status Register After transition");
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
      $display("Writing 0x0100 into the register in ErrorState when Statusregister reads 0x0102");
      `WRITE_REG(VCHIP_STA_ADDR, 16'h0100, 2'b10, 1'b1)
      #10;
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
       #5;

`CHIP_RESET
`CHANGE_STATE_RESET_NORMAL
`CHANGE_STATE_NORMAL_EXP_VIO_OVRFLW
`CHANGE_STATE_ERROR_NORMAL
`CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD
$display("Status register in exp_disable after Normal to Error to normal to exp_vio");
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
$display("Writing 0x0300 into the register in ErrorState when Statusregister reads 0x0308");
      `WRITE_REG(VCHIP_STA_ADDR, 16'h0300, 2'b10, 1'b1)
      #10;
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
       #5;

`CHIP_RESET
`CHANGE_STATE_RESET_NORMAL

$display("");
$display("");
// ALU_OUT Writing values through command register
$display("ALU_OUT Read and write through command register");
for(int i=0;i<4;i++) begin
	$display("");
	$display("Reading ALU_OUT before executing the command");
	`READ_REG(7'h18, data_read, 1'b1)
	#5;
	`DISPLAY_READ_VALUE(VCHIP_ALU_OUT_ADDR, data_read)
	
	$display("Writing 0x0000 to ALU_LEFT");
	`WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h0000, 2'b11, 1'b1)
	#10
	$display("Writing 0x%h to ALU_Right",testvalues[i]);
	`WRITE_REG(VCHIP_ALU_RIGHT_ADDR, testvalues[i], 2'b11, 1'b1)
	#10;
	$display("Writing 0x8001 to Command register to perform addition");
	`WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1)
	#70;
	$display("Reading ALU_OUT After executing the command");
	`READ_REG(7'h18, data_read, 1'b1)
	#5;
	`DISPLAY_READ_VALUE(7'h18, data_read)
	`CHIP_RESET
        `CHANGE_STATE_RESET_NORMAL
	
end
$display("");
$display("");


$display("Testing for Registers read and write for the default values in Reset state");
 
for (int i = 0; i < 7; i++) begin
       $display("");
       `DISPLAY_REG_NAME(reg_addresses[i])
        
        $display("Writing 0xAB56 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hAB56, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
      
        $display("Writing 0x0000 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'h0000, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
       
        $display("Writing 0xAAAA into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
          
        $display("Writing 0x5555 into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'h5555, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
      
        $display("Writing 0xFFFF into the register in Reset state");
       `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b11, 1'b1)
       `READ_REG(reg_addresses[i], data_read, 1'b1)
        #5
       `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
       `CHIP_RESET
       `CHANGE_STATE_RESET_NORMAL
end
       

$display("");
$display("");
$display("");
$display("Testing for register read and write with byte_en");
//Byte Enable(All Registers)

for (int i = 0; i < 7; i = i + 1) begin
        $display("");
        `DISPLAY_REG_NAME(reg_addresses[i])
        
         $display("Writing 0xAAAA with byte_en 00");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b00, 1'b1)  // First write
        `READ_REG(reg_addresses[i], data_read, 1'b1)        // First read
         #5
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)
        

         $display("Writing 0x3456 with byte_en 01");
        `WRITE_REG(reg_addresses[i], 16'h3456, 2'b01, 1'b1)  // Second write
        `READ_REG(reg_addresses[i], data_read, 1'b1)        // Second read
        #5
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

         $display("Writing 0xFFFF with byte_en 10");
        `WRITE_REG(reg_addresses[i], 16'hFFFF, 2'b10, 1'b1)           // Write to alias address
        `READ_REG(reg_addresses[i], data_read, 1'b1)       // Read from register
        #5
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

         $display("Writing 0xAAAA with byte_en 11");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)  // Another write
        `READ_REG(reg_addresses[i], data_read, 1'b1)                  // Read from alias
         #5
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

        `CHIP_RESET
        `CHANGE_STATE_RESET_NORMAL

    end


$display("");
$display("");
$display("");
$display("Testing for register aliasing");
//Aliasing (all registers)
for (int i = 0; i < 7; i = i + 1) begin
	rand_addr=$urandom();
        $display("");
        `DISPLAY_REG_NAME(reg_addresses[i])
        
         $display("writing 0xAAAA with chip select off and reading with chip select on");
        `WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b00, 1'b0)  // Write test value to ALU left register
   	`READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
   	`DISPLAY_READ_VALUE(reg_addresses[i], data_read)

        $display("writing 0x3456 with chip select on and reading with chip select off");
   	`WRITE_REG(reg_addresses[i], 16'h3456, 2'b01, 1'b1)  // Write test value to ALU left register
   	`READ_REG(reg_addresses[i], data_read, 1'b0)         // Read back value from ALU left register
   	`DISPLAY_READ_VALUE(reg_addresses[i], data_read)

 	$display("writing 0xFFFF at a random address 7'h%h and reading from 7'h%h",rand_addr,reg_addresses[i]);
   	`WRITE_REG(rand_addr, 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   	`READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
   	`DISPLAY_READ_VALUE(reg_addresses[i], data_read)

	$display("writing 0xAAAA at 7'h%h  and reading from a random address 7'h%h",reg_addresses[i],rand_addr);
   	`WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11,1'b1)  // Write test value to ALU left register
   	`READ_REG(rand_addr, data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(7'h50, data_read)

        `CHIP_RESET
        `CHANGE_STATE_RESET_NORMAL

    end

for (i = 0; i < 7; i = i + 1) begin
        $display("");
        `DISPLAY_REG_NAME(reg_addresses[i])
        

 	$display("writing 0xFFFF at a 7bit address 7'h%h and reading from 7'h%h",reg_addresses_alias[i],reg_addresses[i]);
   	`WRITE_REG(reg_addresses_alias[i], 16'hFFFF, 2'b11, 1'b1)  // Write test value to ALU left register
   	`READ_REG(reg_addresses[i], data_read, 1'b1)         // Read back value from ALU left register
   	`DISPLAY_READ_VALUE(reg_addresses[i], data_read)

	$display("writing 0xAAAA at 7'h%h  and reading from a 7bit 7'h%h",reg_addresses[i],reg_addresses_alias[i]);
   	`WRITE_REG(reg_addresses[i], 16'hAAAA, 2'b11, 1'b1)  // Write test value to ALU left register
   	`READ_REG(reg_addresses_alias[i], data_read, 1'b1)         // Read back value from ALU left register
        `DISPLAY_READ_VALUE(reg_addresses[i], data_read)

        `CHIP_RESET
        `CHANGE_STATE_RESET_NORMAL

    end




end 

end
end
   
end
   #5 $finish;

end // initial begin

verichip7 verichip7 (.clk           ( clk            ),    // system clock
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

