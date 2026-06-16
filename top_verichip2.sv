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


module top_verichip2 ();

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
logic maroon_val;              //variable to iterate all the values of maroon
logic gold_val;		       //variable to iterate all the values of gold
logic [1:0] test_cases [3:0];
logic [1:0]  test_cases2;



logic [6:0] reg_addresses [7:0]; // Store all register addresses
logic [6:0] seed;
logic [6:0] limit;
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
    test_cases[0] = 2'b00;
    test_cases[1] = 2'b10;
    test_cases[2] = 2'b11;
    test_cases[3] = 2'b01;
    test_cases2[0] = 1'b0;
    test_cases2[1] = 1'b1;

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


initial
begin
   `CLEAR_ALL
   `CHIP_RESET

$display("");
//Reset State
$display("Testing in RESET STATE");

// Iterate over 4 values of maroon and gold
    for (i = 0; i < 4; i++) begin
      maroon_val = test_cases[i][1];  // Extracting bit 1
      gold_val   = test_cases[i][0];  // Extracting bit 0
	$display("maroon =%b  gold=%b",maroon_val,gold_val);
      `CHANGE_STATE_RESET_NORMAL_SM(maroon_val, gold_val)
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
    end 
   `CLEAR_ALL
   `CHIP_RESET
    $display("Trying to change the reset state to Error state (Invalid Transition)");   
    `CHECK_STATE_RESET_ERROR
    #15;
    `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    #5;
    `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
    #15;
    `CHIP_RESET
     $display("Trying to change the reset state to Export vio state (Invalid Transition)");
    #15
    `CHECK_RESET_EXP_VIO_BAD_CMD
    #15
    `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     #5;
     `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)




$display("");
`CHIP_RESET
$display("Testing in NORMAL STATE");
$display("");
//Normal State
`CHANGE_STATE_RESET_NORMAL

   $display("");
   $display("");
    // Iterate over
       for (i = 0; i < 4; i++) begin
         maroon_val = test_cases[i][1];  // Extracting bit 1
         gold_val   = test_cases[i][0];  // Extracting bit 0
         $display("maroon =%b  gold=%b",maroon_val,gold_val);
         `CHANGE_STATE_RESET_NORMAL_SM(maroon_val, gold_val)
         #15;
         `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
         #5;
         `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)
         #50;  // Wait before next iteration
       end

      $display("maroon =%b  gold=%b",maroon_val,gold_val);
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD;
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      `CHIP_RESET
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      `CHANGE_STATE_RESET_NORMAL
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      `CHANGE_STATE_NORMAL_ERROR;
      #15;
      `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
      #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)



//Error State

    `CLEAR_ALL
    `CHIP_RESET

    // Transition to Normal State first
    $display("Transitioning to Normal State:");
    `CHANGE_STATE_RESET_NORMAL  
    #20;

    // Trigger Eror
    $display("Triggering Error");
    `CHANGE_STATE_NORMAL_ERROR
    #30;


    `CHECK_STAREG(16'h0102, 1'b1)  // Expected Status: 0x0008 
    
    
    $display("Testing Input Combinations in Error");
    for (i = 0; i < 4; i++) begin
        maroon_val = test_cases[i][1];
        gold_val   = test_cases[i][0];
        // Maintain violation state check
        $display("maroon = %b, gold = %b", maroon_val, gold_val);
        `CHANGE_STATE_RESET_NORMAL_SM(gold_val, maroon_val)
         #15;
        `CHECK_STAREG(16'h0102, 1'b1)  // 
        #50;
    end


      `CHIP_RESET
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      `CHANGE_STATE_RESET_NORMAL
       `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
       #5;
      `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)

      #15;
 //     `CHANGE_STATE_NORMAL_ERROR;  
      `CHECK_STAREG(16'h0002,1'b1)

      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)
//       export_disable <= 1'b1; 



      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)

      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)


       export_disable <= 1'b1;     
      `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD;            
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0208,1'b1)




           

     


   // Reset
    $display("Resetting from Error Violation:");
    `CHIP_RESET
    #25;
    `CHECK_STAREG(16'h0000, 1'b1)  // Verify Reset State

    // Valid Transition back to Normal
    $display("Valid Transition to Normal State:");
    `CHANGE_STATE_RESET_NORMAL // maroon=0, gold=1
    `CHECK_STAREG(16'h0001, 1'b1)  // Verify Normal State


//Export violation state
    `CLEAR_ALL
    `CHIP_RESET

    // Transition to Normal State first
    $display("Transitioning to Normal State:");
    `CHANGE_STATE_RESET_NORMAL  
    #20;

    // Trigger Export Violation
    $display("Triggering Export Violation:");
    `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD
    #30;

    `CHECK_STAREG(16'h0008, 1'b1)  // Expected Status: 0x0008 
    
    // Test All Input Combinations in Export Violation
    $display("Testing Input Combinations in Export Violation:");
    for (i = 0; i < 4; i++) begin
        maroon_val = test_cases[i][1];
        gold_val   = test_cases[i][0];
        // Maintain violation state check
        $display("maroon = %b, gold = %b", maroon_val, gold_val);
        `CHANGE_STATE_RESET_NORMAL_SM(maroon_val, gold_val)
         #15;
        `CHECK_STAREG(16'h0008, 1'b1)  // Should remain in Export Violation
        #50;
    end


      export_disable = 1'b0;
      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)

      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)

      `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)                               
      `WRITE_REG(6'h08,16'h8008,2'b11,1'b1) 
      `CHECK_STAREG(16'h0102,1'b1)
 
      export_disable <= 1'b1; 
     `CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD;
     `WRITE_REG(6'h08,16'h8005,2'b11,1'b1)   
     `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
     `DISPLAY_READ_VALUE(VCHIP_STA_ADDR, data_read)


   // Reset from Export Violation
    $display("Resetting from Export Violation:");
    `CHIP_RESET
    #25;
    `CHECK_STAREG(16'h0000, 1'b1)  // Verify Reset State

    // Valid Transition back to Normal
    $display("Valid Transition to Normal State:");
    `CHANGE_STATE_RESET_NORMAL // maroon=0, gold=1
    `CHECK_STAREG(16'h0001, 1'b1)  // Verify Normal State




     
   #5 $finish;

end // initial begin

verichip2 verichip2 (.clk           ( clk            ),    // system clock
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

