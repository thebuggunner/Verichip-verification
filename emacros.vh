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
      else if ((data_read & 16'h000F) === check_val)                   \
         $display("CHECK PASSED: Expected 0x%h, Got 0x%h", check_val, data_read); \
      else                                           \
         $display("CHECK FAILED: Expected 0x%h, Got 0x%h", check_val, data_read); \
   end


/*
   begin                                             \
      `READ_REG(VCHIP_STA_ADDR, data_read, cs)       \
      if ((data_read & 16'h000F) === check_val)                   \
         $display("CHECK PASSED: Expected 0x%h, Got 0x%h", check_val, data_read); \
      else                                           \
         $display("CHECK FAILED: Expected 0x%h, Got 0x%h", check_val, data_read); \
   end
*/

//reset to error
`define CHECK_STATE_RESET_ERROR    \
   export_disable <= 1'b0;                 \
   `WRITE_REG(6'h0C,16'h0300,2'b11,1'b1)        \
    #5;                             \
   `WRITE_REG(6'h08,16'h8008,2'b11,1'b1)        \
   #10;                               \
   `SET_READ(VCHIP_STA_ADDR, 1'b1)    \
   #10 \
   `CHECK_VAL(16'h0000)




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



/*                 
// Check register macro
`define CHECK_STAREG(addr,check_val, cs)          \
   begin                                             \
      `READ_REG(VCHIP_STA_ADDR, data_read, cs)       \
      if (check_cal=== 16'hxxxx)   \
         $display("Current Status Register Value: 0x%h", data_read) \
      else if (data_read === check_val)                   \
         $display("CHECK PASSED: Expected 0x%h, Got 0x%h", check_val, data_read); \
      else                                           \
         $display("CHECK FAILED: Expected 0x%h, Got 0x%h", check_val, data_read); \
   end
*/
   




                                                                                                                                                                   
                                                                                                                                                                     
