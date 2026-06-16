
`timescale 1ns/1ps

//`include "emacros.vh"
`define CHANGE_STATE_ERROR_NORMAL    \
   maroon <= 1'b1;                   \
   gold   <= 1'b0;                   \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10 \
   `CHECK_VAL(16'h0101)

`define CHANGE_STATE_RESET_NORMAL     \
   maroon <= 1'b0;                   \
   gold   <= 1'b1;                   \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #35 \
   `CHECK_VAL(16'h0001)

// Macro for writing a value to a register
`define WRITE_REG(addr, wval, bytes, cs)  \
   wait(clk == 1'b0);                        \
  `SET_WRITE(addr, wval, bytes, cs)         \
   wait(clk == 1'b1);                      \
  `CLEAR_BUS                              \
   wait(clk == 1'b0);                        

// Macro to retrieve the read value (using data_out from verichip.sv)
`define GET_READ_VALUE data_out

// Macro for reading a register, assigning the value to 'rval'
`define READ_REG(addr, rval,cs) \
   wait(clk == 1'b0);        \
   `SET_READ(addr,cs)           \
   wait(clk == 1'b1);        \
   rval = `GET_READ_VALUE;   \
   `CLEAR_BUS                \
   wait(clk == 1'b0);

// Macro for displaying the value read from a register
`define DISPLAY_READ_VALUE(addr, rval)   \
$display("Read Value from Address 0x%h: 0x%h", addr, rval);



// Macro to transition from Normal to Error state
`define CHANGE_STATE_NORMAL_ERROR    \
   export_disable <= 1'b0;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(6'h08,16'h8008,2'b11,1'b1)        \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
   #10 \
   `CHECK_VAL(16'h0102)




// Macro to transition from Normal to Error state with Overflow
`define CHANGE_STATE_NORMAL_ERROR_OVRFLOW    \
   export_disable <= 1'b0;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
   #5; \
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h8000, 2'b11, 1'b1)\
   #10; \
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'hFFFF, 2'b11, 1'b1)\
   #10;       \
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1) \
   #70;\
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10; \
   `CHECK_VAL(16'h0102)



// Macro to transition from Normal to Exp_vio state with bad _command
`define CHANGE_STATE_NORMAL_EXP_VIO_BAD_CMD   \
   export_disable <= 1'b1;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(6'h08,16'h8005,2'b11,1'b1)        \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10 \
   `CHECK_VAL(16'h0208)

// Macro to transition from Normal to Exp_vio state with overflow
`define CHANGE_STATE_NORMAL_EXP_VIO_OVRFLW  \
   export_disable <= 1'b1;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h8000, 2'b11, 1'b1)\
   #10; \
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'hFFFF, 2'b11, 1'b1)\
   #10;       \
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1) \
   #70;\
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10; \
   `CHECK_VAL(16'h0102)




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



// Macros for state machines

//Error to normal transition
`define CHANGE_STATE_ERROR_NORMAL_SM(maroon_val, gold_val)  \
   maroon <= maroon_val;                                 \
   gold   <= gold_val;                                   \
   #10;                                                 \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)                      \
   #10;                                                 \
   `CHECK_VAL(16'h0101)

//Reset to normal transition
`define CHANGE_STATE_RESET_NORMAL_SM(maroon_val, gold_val)  \
   maroon <= maroon_val;                                 \
   gold   <= gold_val;                                   \
   #10;                                                 \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)                      \
   #35;                                                 \
   `CHECK_VAL(16'h0001)




// Check register macro
`define CHECK_STAREG(check_val, cs)          \
   begin                                             \
      `READ_REG(VCHIP_STA_ADDR, data_read, cs)      \
      if (data_read === 16'hxxxx)                   \
         $display("ERROR: data_read is unknown (xxxx)");  \
      else if ((data_read & 16'h0F0F) === check_val)                   \
         $display("CHECK PASSED: Expected 0x%h, Got 0x%h", check_val, data_read); \
      else                                           \
         $display("CHECK FAILED: Expected 0x%h, Got 0x%h", check_val, data_read); \
   end




//reset to Exp_vio
`define CHECK_RESET_EXP_VIO_BAD_CMD   \
   export_disable <= 1'b1;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(6'h08,16'h8005,2'b11,1'b1)        \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10 \
   `CHECK_STAREG(16'h0000, 1'b1)

//Error to Exp_vio
`define CHECK_STATE_ERROR_EXP_VIO_BAD_CMD   \
   export_disable <= 1'b1;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(6'h08,16'h8005,2'b11,1'b1)        \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10 \
   `CHECK_STAREG(16'h0102, 1'b1)


//Exp_vio to Error
`define CHECK_STATE_EXP_VIO_ERROR_OVRFLOW    \
   export_disable <= 1'b0;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
   #5; \
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h8000, 2'b11, 1'b1)\
   #10; \
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'hFFFF, 2'b11, 1'b1)\
   #10;       \
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1) \
   #70;\
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
    #10; \
   `CHECK_VAL(16'h0208)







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


module top_verichip3 ();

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

//integer i; 
//logic maroon_val;              //variable to iterate all the values of maroon
//logic gold_val;		       //variable to iterate all the values of gold
logic [1:0] test_cases [3:0];
logic [1:0]  test_cases2;

//ALU_TEST related variables
//logic [15:0] test_left_values [3:0] = '{16'h7FFF, 16'h000A, 16'h0005, 16'h8000};
logic [15:0] test_left_values [3:0] = '{16'h0004, 16'h0006, 16'h0005, 16'h8000};
logic [15:0] test_right_values [3:0] = '{16'h0002, 16'h0003, 16'h0001, 16'h0004};
logic [15:0] cmd_val;
reg [15:0] expected_out;
logic [15:0] data_read1;
logic [15:0] data_read2;
logic [15:0] status_read; // Variable to store status  read


logic [15:0] commands [8:0];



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
    commands[0] = 16'h8000;
    commands[1] = 16'h8001;   
    commands[2] = 16'h8002;
    commands[3] = 16'h8003;
    commands[4] = 16'h8004;
    commands[5] = 16'h8005;
    commands[6] = 16'h8006;
    commands[7] = 16'h8007;
    commands[8] = 16'h8008;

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


// Reset State testing

$display("----- RESET STATE ALU TESTING -----");
    
    for (int i = 0; i < 16;i++) begin

        `WRITE_REG(VCHIP_ALU_LEFT_ADDR, test_left_values[i % 4], 2'b11, 1'b1)
	`READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);	

        `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, test_right_values[i % 4], 2'b11, 1'b1)
	`READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);

        `WRITE_REG(VCHIP_CMD_ADDR, {1'b1, i[14:0]}, 2'b11, 1'b1)
        `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
	$display("Command Register_Value=16'h%h",data_read);


	`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
        $display("ALU_OUT Register_Value=16'h%h",data_read);
$display("");
	`CHECK_STAREG(16'h0000, 1'b1)
$display("");
    end


//Normal State with Valid=0 testing

$display("");
$display("Reset To Normal Valid bit =0");
`CHANGE_STATE_RESET_NORMAL 
`CHECK_STAREG(16'h0001, 1'b1)

$display("----- NORMAL STATE ALU TESTING With Valid=0-----");
    for (int i = 0; i < 16; i++) begin

        `WRITE_REG(VCHIP_ALU_LEFT_ADDR, test_left_values[i % 4], 2'b11, 1'b1)
	`READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);
 	#15;	

        `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, test_right_values[i % 4], 2'b11, 1'b1)
	`READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);
	#15;

        `WRITE_REG(VCHIP_CMD_ADDR, {1'b0, i[14:0]}, 2'b11, 1'b1)
        `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
	$display("Command Register_Value=16'h%h",data_read);

	#80;

	`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
        $display("ALU_OUT Register_Value=16'h%h",data_read);

$display("");
	`CHECK_STAREG(16'h0001, 1'b1)
$display("");
    end

$display("\n----- NORMAL STATE ALU TESTING -----");
$display("\n----- Valid = 1-----");



 for (int i = 0; i < 16 ; i++) begin



        `WRITE_REG(VCHIP_ALU_LEFT_ADDR, test_left_values[i % 4], 2'b11, 1'b1)
        `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read1, 1'b1)
        $display("ALU_LEFT_Value=16'h%h", data_read1);
        $display("");
	#15

        `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, test_right_values[i % 4], 2'b11, 1'b1)
        `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read2, 1'b1)
        $display("ALU_RIGHT_Value=16'h%h", data_read2);
        $display("");
	#15

    
         cmd_val = 16'h8000;
         cmd_val = cmd_val+ (i);

        $display(" cmd_val=%h",cmd_val);
        $display("");
         #50;
        `WRITE_REG(VCHIP_CMD_ADDR, cmd_val , 2'b11, 1'b1)
         #50;
        `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
        $display("Command Register_Value=16'h%h",data_read);

        // Case statement for expected output
        case (cmd_val)
            16'h8000: expected_out = 16'h0000;
          
            16'h8001: expected_out = test_left_values[i % 4] + test_right_values[i % 4]; // ADD
           
            16'h8002: expected_out = test_left_values[i % 4] - test_right_values[i % 4]; // SUB
	   
            16'h8003: expected_out = test_left_values[i % 4]; // MOVE TO LEFT
	  
            16'h8004: expected_out = test_right_values[i % 4];// MOVE TO RIGHT
	 
            16'h8005: expected_out = test_right_values[i % 4]; // SWAP
	  
            16'h8006: expected_out = test_left_values[i % 4] << test_right_values[i % 4]; // SHIFT LEFT
	   
            16'h8007: expected_out = test_left_values[i % 4] >> test_right_values[i % 4]; // SHIFT RIGHT
            default: expected_out = 16'hXXXX; // Illegal command
        endcase
        

	
       
        $display("ALU_OUT Register_Value=16'h%h", expected_out);
        $display("");
	#50;
	`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
   
         
        `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read1, 1'b1)
        $display("ALU_LEFT_Value_AFTER_Comand_EXEC=16'h%h", data_read1);
        $display("");

      
        `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read2, 1'b1)
        $display("ALU_RIGHT_Value_AFTER_COMMAND_EXEC=16'h%h", data_read2);
        $display("");


	 // Verify ALU Output
        if (cmd_val[3:0] >=4'h0 && cmd_val[3:0] <=4'h7) begin
	   
	  //`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
             #50;
            if (data_read == expected_out)
                $display("PASS: Expected ALU_OUT=0x%h, Got ALU_OUT=0x%h", expected_out, data_read);
            else
                $display("FAIL: Expected ALU_OUT=0x%h, Got ALU_OUT=0x%h", expected_out, data_read);
        end

        // Verify Illegal Commands Lead to Error State
        if (cmd_val[3:0] > 4'h7) begin
           `READ_REG(VCHIP_STA_ADDR, status_read, 1'b1)
            if (status_read[3:0] == 4'h2)
                $display("PASS: Illegal command 0x%h correctly triggered Error state.", cmd_val);
            else
                $display("FAIL: Illegal command 0x%h did not trigger Error state.", cmd_val);
        end

     #70
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
   
       
   `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
    $display("COMMAND Register_Value=16'h%h",data_read);    


	`CHIP_RESET

	//Normal State

	`CHANGE_STATE_RESET_NORMAL


end

       
//EXP VIO STATE TEST
$display("\n----- EXP VIO STATE ALU TESTING -----");
$display("\n----- Valid = 1-----");



 for (int i = 0; i < 16 ; i++) begin

	export_disable = 1;

        `WRITE_REG(VCHIP_ALU_LEFT_ADDR, test_left_values[i % 4], 2'b11, 1'b1)
        `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read1, 1'b1)
        $display("ALU_LEFT_Value=16'h%h", data_read1);
        $display("");
	#15

        `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, test_right_values[i % 4], 2'b11, 1'b1)
        `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read2, 1'b1)
        $display("ALU_RIGHT_Value=16'h%h", data_read2);
        $display("");
	#15

    
         cmd_val = 16'h8000;
         cmd_val = cmd_val+ (i);

        $display(" cmd_val=%h",cmd_val);
        $display("");
         #50;
        `WRITE_REG(VCHIP_CMD_ADDR, cmd_val , 2'b11, 1'b1)
         #50;
        `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
        $display("Command Register_Value=16'h%h",data_read);

        // Case statement for expected output
        case (cmd_val)
            16'h8000: expected_out = 16'h0000;
          
            16'h8001: expected_out = test_left_values[i % 4] + test_right_values[i % 4]; // ADD
           
            16'h8002: expected_out = test_left_values[i % 4] - test_right_values[i % 4]; // SUB
	   
            16'h8003: expected_out = test_left_values[i % 4]; // MOVE TO LEFT
	  
            16'h8004: expected_out = test_right_values[i % 4];// MOVE TO RIGHT
	 
            16'h8005: expected_out = test_right_values[i % 4]; // SWAP
	  
            16'h8006: expected_out = test_left_values[i % 4] << test_right_values[i % 4]; // SHIFT LEFT
	   
            16'h8007: expected_out = test_left_values[i % 4] >> test_right_values[i % 4]; // SHIFT RIGHT
            default: expected_out = 16'hXXXX; // Illegal command
        endcase
        

	
       
        $display("ALU_OUT Register_Value=16'h%h", expected_out);
        $display("");
	#50;
	`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
   
         
        `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read1, 1'b1)
        $display("ALU_LEFT_Value_AFTER_Comand_EXEC=16'h%h", data_read1);
        $display("");

      
        `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read2, 1'b1)
        $display("ALU_RIGHT_Value_AFTER_COMMAND_EXEC=16'h%h", data_read2);
        $display("");


	 // Verify ALU Output
        if (cmd_val[3:0] >=4'h0 && cmd_val[3:0] <=4'h7) begin
	   
	  //`READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
             #50;
            if (data_read == expected_out)
                $display("PASS: Expected ALU_OUT=0x%h, Got ALU_OUT=0x%h", expected_out, data_read);
            else
                $display("FAIL: Expected ALU_OUT=0x%h, Got ALU_OUT=0x%h", expected_out, data_read);
        end

        // Verify Illegal Commands Lead to Error State
        if (cmd_val[3:0] > 4'h7) begin
           `READ_REG(VCHIP_STA_ADDR, status_read, 1'b1)
            if (status_read[3:0] == 4'h8)
                $display("PASS: Illegal command 0x%h correctly triggered EXP VIO state.", cmd_val);
            else
                $display("FAIL: Illegal command 0x%h did not trigger EXP VIO state.", cmd_val);
        end

     #70
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
   
       
   `READ_REG(VCHIP_CMD_ADDR, data_read, 1'b1)
    $display("COMMAND Register_Value=16'h%h",data_read);    


	`CHIP_RESET

	//Normal State

	`CHANGE_STATE_RESET_NORMAL


end






//Overflow testing

$display("");
$display("Overflow testing in Normal");
$display("");
//overflow through addition
    // 1. Test Normal -> Error state transition (overflow with export_disable=0)->Addition
    $display("--- Testing Normal->Error transition (overflow with export_disable=0)-> Addition) ---");
    `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1) 
  $display("Before Command Execution");       
   #5; 
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);	
   #10; 
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'h8000, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);	
   #10;       
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1) 
   #80;
$display("");
  // Reads after command executions
   $display("After Command Execution");
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
    `CHECK_STAREG(16'h0102, 1'b1)
    
    #25;
    `CHIP_RESET
     #30;
    `CHANGE_STATE_RESET_NORMAL


     #25;
    `CHECK_STAREG(16'h0001, 1'b1)

$display("");
    // 2. Test Normal -> Error state transition (overflow with export_disable=0)->subtraction  
   $display("--- Testing Normal->Error transition (overflow with export_disable=0)-> Subtraction) ---");          
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        
   #5; 
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h7FFF, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);	
   #10; 
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'h8000, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);	
   #10;       
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8002, 2'b11, 1'b1) 
   #80;
$display("");
   // Reads after command execution
   $display("After Command Execution");
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
    `CHECK_STAREG(16'h0102, 1'b1)
    #25;
   //swithcing from Reset to Normal
    `CHIP_RESET
     #30;
    `CHANGE_STATE_RESET_NORMAL
     #25;

$display("");

  // 3. Test Normal -> Overflow state transition (overflow with export_disable=1)-> Addition
    $display("--- Testing Normal->Overflow transition (overflow with export_disable=1)-> Addition) ---");
    export_disable <= 1'b1;  
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        
   #5; 
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'hFFFF, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);	
   #10; 
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'h8000, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);	
   #10;       
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8001, 2'b11, 1'b1) 
   #80;
$display("");
   // Reads after command executions
   $display("After Command Execution");
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
    `CHECK_STAREG(16'h0102, 1'b1)
 
//swithcing from Error to Normal
    `CHIP_RESET
     #30;
    `CHANGE_STATE_RESET_NORMAL
     #25;
    `CHECK_STAREG(16'h0001, 1'b1)

$display("");
 //3. Test Normal -> Overflow state transition (overflow with export_disable=1)-> Subtraction
   $display("--- Testing Normal->Overflow transition (overflow with export_disable=1)-> Subtraction) ---");
   export_disable <= 1'b1;                 
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        
   #5; 
   `WRITE_REG(VCHIP_ALU_LEFT_ADDR, 16'h7FFF, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
	$display("ALU_LEFT_Value=16'h%h",data_read);	
   #10; 
   `WRITE_REG(VCHIP_ALU_RIGHT_ADDR, 16'h8000, 2'b11, 1'b1)
   `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
	$display("ALU_RIGHT_Value=16'h%h",data_read);	
   #10;       
   `WRITE_REG(VCHIP_CMD_ADDR, 16'h8002, 2'b11, 1'b1) 
   #80;
$display("");
   // Reads after command executions
   $display("After Command Execution");
    `READ_REG(VCHIP_ALU_RIGHT_ADDR, data_read, 1'b1)
    $display("ALU_RIGHT_Value=16'h%h",data_read);
   
    `READ_REG(VCHIP_ALU_LEFT_ADDR, data_read, 1'b1)
    $display("ALU_LEFT_Value=16'h%h",data_read);

   `READ_REG(VCHIP_ALU_OUT_ADDR, data_read, 1'b1)
    $display("ALU_OUT Register_Value=16'h%h",data_read);

   `READ_REG(VCHIP_STA_ADDR, data_read, 1'b1)
    $display("STATUS Register_Value=16'h%h",data_read);
    `CHECK_STAREG(16'h0102, 1'b1)
 














   
 // End test properly with required clock cycles
    wait(clk == 1'b0);
    wait(clk == 1'b1);
    wait(clk == 1'b0); 
 $finish;

end // initial begin

verichip3 verichip3 (.clk           ( clk            ),    // system clock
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