--  Two-input neuron for the live page.
--
--  Plain Ada. Weighted_Sum and Fire in the parent are the proof.
--  This wrapper is not a proof target. JavaScript moves the
--  sliders and reads two strings back. A slider step is one
--  sixteenth of a real unit, from -8 to 8, and the conversion
--  into Signal is exact (Scale / 16 is an integer). An index
--  outside 1 .. 2, a step outside that range, or a kind other
--  than ReLU or hard-tanh is ignored. A byte index outside the
--  text reads as 0.
--
--  The stored sliders are this wrapper's state. The proved
--  functions have no hidden state.
package AI_Amplifier.Neuron.Demo
  with SPARK_Mode => Off
is

   procedure Set_Input (Index : Integer; Sixteenths : Integer)
     with Export, Convention => C, External_Name => "aa_neuron_set_in";

   procedure Set_Weight (Index : Integer; Sixteenths : Integer)
     with Export, Convention => C, External_Name => "aa_neuron_set_w";

   procedure Set_Bias (Sixteenths : Integer)
     with Export, Convention => C, External_Name => "aa_neuron_set_b";

   --  0 is ReLU. 1 is hard-tanh. Any other value is ignored.
   procedure Set_Kind (Kind : Integer)
     with Export, Convention => C, External_Name => "aa_neuron_set_kind";

   procedure Run
     with Export, Convention => C, External_Name => "aa_neuron_run";

   function Sum_Length return Integer
     with Export, Convention => C, External_Name => "aa_neuron_sum_len";

   function Sum_Byte (Index : Integer) return Integer
     with Export, Convention => C, External_Name => "aa_neuron_sum_byte";

   function Out_Length return Integer
     with Export, Convention => C, External_Name => "aa_neuron_out_len";

   function Out_Byte (Index : Integer) return Integer
     with Export, Convention => C, External_Name => "aa_neuron_out_byte";

end AI_Amplifier.Neuron.Demo;
