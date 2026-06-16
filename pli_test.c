#include "acc_user.h"

int pli_function(char * value);   // declare prototype

pli_test_next()
{
  int next_value;
  char *data_out_str;

  handle data_out_handle, data_in_handle;
  p_acc_value value;
  
    //handle to data_out
  data_out_handle = acc_handle_object("top_pli_test.data_out");
  data_out_str = acc_fetch_value(data_out_handle, "%d", value);

  next_value = pli_function(data_out_str);

  data_in_handle = acc_handle_object("top_pli_test.data_in");
  static s_setval_delay delay_s = { { 0, 1, 0, 0.0 }, accNoDelay };
  static s_setval_value value_s = { accIntVal };
  value_s.value.integer = next_value;
  acc_set_value(data_in_handle, &value_s, &delay_s);


}
