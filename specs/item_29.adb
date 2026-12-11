--  Item 29. Fixed-point neuron. The numbers below are the
--  hand-worked cases: all zero, a negative bias, the saturated
--  sum, and a hand-set XOR net. The net is not trained. This
--  file does not run GNATprove. The proof is proof/item_29.out.
--  specs/LOCK records this file. The lock gate and the
--  lock-compare rule both see it.
with Ada.Text_IO;
with AI_Amplifier.Neuron;
with AI_Amplifier.Tensors;

procedure Item_29
  with SPARK_Mode => Off
is
   package N renames AI_Amplifier.Neuron;
   use type N.Accumulator;

   function Zero_Sum return N.Accumulator is
      W : constant N.Weight_Vector (1 .. 2) := (others => 0);
      X : constant N.Input_Vector (1 .. 2) := (others => 0);
   begin
      return N.Weighted_Sum (W, X, 0);
   end Zero_Sum;

   function Bias_Sum return N.Accumulator is
      W : constant N.Weight_Vector (1 .. 0) := (others => 0);
      X : constant N.Input_Vector (1 .. 0) := (others => 0);
   begin
      return N.Weighted_Sum (W, X, N.Signal (-N.Scale));
   end Bias_Sum;

   function Sat_Sum return N.Accumulator is
      W : constant N.Weight_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'Last);
      X : constant N.Input_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'Last);
   begin
      return N.Weighted_Sum (W, X, N.Signal'Last);
   end Sat_Sum;

   One_S : constant N.Signal := N.Signal (N.Scale);
   Neg_S : constant N.Signal := N.Signal (-N.Scale);
   Neg_2 : constant N.Signal := N.Signal (-2 * N.Scale);

   function Narrow (Value : N.Accumulator) return N.Signal is
      Scale_A : constant N.Accumulator := N.Accumulator (N.Scale);
   begin
      pragma Assert (Value rem Scale_A = 0);
      return N.Signal (Value / Scale_A);
   end Narrow;

   function Xor_Out (A, B : N.Signal) return N.Accumulator is
      Hidden : N.Layer (1 .. 2);
      X : constant N.Input_Vector (1 .. 2) := (A, B);
      H : N.Output_Vector (1 .. 2);
      Out_L : N.Layer (1 .. 1);
      OX : N.Input_Vector (1 .. 2);
      Y : N.Output_Vector (1 .. 1);
   begin
      Hidden (1) :=
        (Count => 2,
         Weight => (1 => One_S, 2 => One_S, others => 0),
         Bias => 0,
         Kind => N.ReLU);
      Hidden (2) :=
        (Count => 2,
         Weight => (1 => One_S, 2 => One_S, others => 0),
         Bias => Neg_S,
         Kind => N.ReLU);
      H := N.Layer_Out (Hidden, X);
      OX := (Narrow (H (1)), Narrow (H (2)));
      Out_L (1) :=
        (Count => 2,
         Weight => (1 => One_S, 2 => Neg_2, others => 0),
         Bias => 0,
         Kind => N.ReLU);
      Y := N.Layer_Out (Out_L, OX);
      return Y (1);
   end Xor_Out;
begin
   pragma Assert (N.Max_Inputs = AI_Amplifier.Tensors.Max_Extent);
   pragma Assert (N.Scale = 2 ** 16);
   pragma Assert (Zero_Sum = 0);
   pragma Assert (N.Fire (Zero_Sum, N.ReLU) = 0);
   pragma Assert (N.Fire (Zero_Sum, N.Hard_Tanh) = 0);
   pragma Assert (Bias_Sum = -N.One);
   pragma Assert (N.Fire (Bias_Sum, N.ReLU) = 0);
   pragma Assert (N.Fire (Bias_Sum, N.Hard_Tanh) = -N.One);
   pragma Assert (Sat_Sum = N.Accumulator'Last);
   pragma Assert (N.Fire (Sat_Sum, N.ReLU) = N.Accumulator'Last);
   pragma Assert (N.Fire (Sat_Sum, N.Hard_Tanh) = N.One);
   pragma Assert (Xor_Out (0, 0) = 0);
   pragma Assert (Xor_Out (One_S, 0) = N.One);
   pragma Assert (Xor_Out (0, One_S) = N.One);
   pragma Assert (Xor_Out (One_S, One_S) = 0);
   Ada.Text_IO.Put_Line ("item 29 pass");
end Item_29;
