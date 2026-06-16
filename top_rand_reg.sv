`timescale 1ns/1ps

module top_rand_reg ();

logic clk;                       // system clock
logic rst_b;                     // chip reset
logic [15:0] data_in;            // input data bus
logic [15:0] data_out;           // output data bus

logic [31:0] random_val;         // random left value

logic [31:0] seed;
logic [31:0] limit;
integer count;
localparam LIMIT = 5;

initial
begin
   clk      <= 1'b0;
   rst_b    <= 1'b0;
   #5 rst_b <= 1'b1;
// waiting five tics to set reset to 1
   while ( 1 )
   begin
      #5 clk <= 1'b1;
      #5 clk <= 1'b0;
   end
end

initial
begin
   // CHANGE here to accept DECIMAL command line arguments for SEED and LIMIT
   // use a default if no command line argument provided
   
   if($value$plusargs("USE_SEED=%d",seed))$display("using provided seed %d",seed);
   else
     seed= $urandom();
     $display("using default seed : %d",seed);
  
   if($value$plusargs("RAND_LIMIT=%d",limit))
      $display("using provided limit %d",limit);
   else
     limit= LIMIT;
     $display("using default limit: %d",limit);

   // we need to get rid of the above commands and change it to be able to accept values in decimal from command line
end

// modify this initial block to initialize the random number generate
// and generate the random numbers

initial

begin
   wait(rst_b === 1'b1);  //until rest is explicitly set to 1 we cant move forward, this is causing this initial block to wait for 5 tics before its starts executing.
   random_val=$urandom(seed);

   for ( count = 0 ; count < limit ; count = count + 1 )
   begin
     wait(clk == 1'b0);
     random_val = $urandom();  // REPLACE this line! with random value generator which uses the seed input provided from the command line
     wait(clk == 1'b1);
   end

   wait(clk == 1'b0);   // MUST LEAVE SO GRADING WORKS!
   wait(clk == 1'b1);
   wait(clk == 1'b0);
   $finish;
end // initial begin

assign data_in = random_val[15:0];

rand_reg rand_reg (.clk           ( clk            ),    // system clock
                   .rst_b         ( rst_b          ),    // chip reset
                   .data_in       ( data_in        ),    // data bus

                   .data_out      ( data_out       ) );  // output data bus

//uncomment to print data out to terminal
always @ ( data_out )
  $display("%h",data_out);

// uncomment this code if you want to generate waves
//initial
//begin
// $fsdbDumpfile("top_rand_reg.fsdb");
// $fsdbDumpvars(0,rand_reg);
//end

endmodule
