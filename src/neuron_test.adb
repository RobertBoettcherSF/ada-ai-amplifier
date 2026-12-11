with Ada.Assertions;
with Ada.Command_Line;
with Ada.Text_IO;
with AI_Amplifier.Neuron.Demo;

--  Hand-worked fixed-point cases, and a hand-set XOR net.
--  The net is not trained. One linear neuron does not separate
--  XOR, so the net is two layers. The second layer's inputs are
--  the first layer's outputs divided by Scale, and those
--  quotients are exact for these weights.
procedure Neuron_Test
  with SPARK_Mode => Off
is
   package N renames AI_Amplifier.Neuron;
   package IO renames Ada.Text_IO;
   use type N.Accumulator;

   Failures : Natural := 0;
   Cases    : Natural := 0;

   procedure Mark is
   begin
      Cases := Cases + 1;
   end Mark;

   procedure Fail (Message : String) is
   begin
      IO.Put_Line ("FAIL " & Message);
      Failures := Failures + 1;
   end Fail;

   procedure Expect (Name : String; Got, Want : N.Accumulator) is
   begin
      Mark;
      if Got /= Want then
         Fail (Name);
      end if;
   end Expect;

   function S (Value : Integer) return N.Signal is
     (N.Signal (Value));

   --  Real 1, 2, and -1, as Signals.
   Two : constant N.Accumulator := 2;
   One_S : constant N.Signal := N.Signal (N.Scale);
   Two_S : constant N.Signal := N.Signal (2 * N.Scale);
   Neg_S : constant N.Signal := N.Signal (-N.Scale);
   Neg_2 : constant N.Signal := N.Signal (-2 * N.Scale);

   function Narrow (Value : N.Accumulator) return N.Signal is
      Scale_A : constant N.Accumulator := N.Accumulator (N.Scale);
      Quotient : constant N.Accumulator := Value / Scale_A;
   begin
      pragma Assert (Value rem Scale_A = 0);
      pragma Assert (Quotient >= N.Accumulator (N.Signal'First));
      pragma Assert (Quotient <= N.Accumulator (N.Signal'Last));
      return N.Signal (Quotient);
   end Narrow;

   function Sum_Text return String is
      Text : String (1 .. AI_Amplifier.Neuron.Demo.Sum_Length);
   begin
      for I in Text'Range loop
         Text (I) :=
           Character'Val (AI_Amplifier.Neuron.Demo.Sum_Byte (I));
      end loop;
      return Text;
   end Sum_Text;

   function Out_Text return String is
      Text : String (1 .. AI_Amplifier.Neuron.Demo.Out_Length);
   begin
      for I in Text'Range loop
         Text (I) :=
           Character'Val (AI_Amplifier.Neuron.Demo.Out_Byte (I));
      end loop;
      return Text;
   end Out_Text;
begin
   --  All zero. The sum is 0. Both activations stay 0.
   declare
      W : constant N.Weight_Vector (1 .. 4) := (others => 0);
      X : constant N.Input_Vector (1 .. 4) := (others => 0);
      Post : constant N.Accumulator := N.Weighted_Sum (W, X, 0);
   begin
      Expect ("zero sum", Post, 0);
      Expect ("zero relu", N.Fire (Post, N.ReLU), 0);
      Expect ("zero hard-tanh", N.Fire (Post, N.Hard_Tanh), 0);
   end;

   --  Empty list, bias -1. The sum is the real number -1, which
   --  is -One on the product scale. ReLU replaces it with 0.
   --  Hard-tanh keeps -1.
   declare
      W : constant N.Weight_Vector (1 .. 0) := (others => 0);
      X : constant N.Input_Vector (1 .. 0) := (others => 0);
      Post : constant N.Accumulator := N.Weighted_Sum (W, X, Neg_S);
   begin
      Expect ("negative bias sum", Post, -N.One);
      Expect ("negative bias relu", N.Fire (Post, N.ReLU), 0);
      Expect ("negative bias hard-tanh", N.Fire (Post, N.Hard_Tanh), -N.One);
   end;

   --  Every input and every weight at +8, bias at +8, all 32
   --  inputs. The sum is the top of the accumulator. ReLU keeps
   --  it. Hard-tanh clamps it to +1.
   declare
      W : constant N.Weight_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'Last);
      X : constant N.Input_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'Last);
      Post : constant N.Accumulator :=
        N.Weighted_Sum (W, X, N.Signal'Last);
   begin
      Expect ("saturated sum", Post, N.Accumulator'Last);
      Expect ("saturated relu", N.Fire (Post, N.ReLU), N.Accumulator'Last);
      Expect ("saturated hard-tanh", N.Fire (Post, N.Hard_Tanh), N.One);
   end;

   --  Weights at -8, inputs at +8, bias at -8. The sum is the
   --  bottom of the accumulator.
   declare
      W : constant N.Weight_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'First);
      X : constant N.Input_Vector (1 .. N.Max_Inputs) :=
        (others => N.Signal'Last);
      Post : constant N.Accumulator :=
        N.Weighted_Sum (W, X, N.Signal'First);
   begin
      Expect ("negative saturated sum", Post, N.Accumulator'First);
      Expect ("negative saturated relu", N.Fire (Post, N.ReLU), 0);
      Expect
        ("negative saturated hard-tanh", N.Fire (Post, N.Hard_Tanh), -N.One);
   end;

   --  1 * 2 + (-1) * 1 + (-1/2) = 1/2.
   --  Written as the three terms, not as a second copy of the loop.
   declare
      W : constant N.Weight_Vector (1 .. 2) := (One_S, Neg_S);
      X : constant N.Input_Vector (1 .. 2) := (Two_S, One_S);
      B : constant N.Signal := S (-N.Scale / 2);
      Want : constant N.Accumulator :=
        N.Accumulator (One_S) * N.Accumulator (Two_S)
        + N.Accumulator (Neg_S) * N.Accumulator (One_S)
        + N.Accumulator (B) * N.Accumulator (N.Scale);
      Post : constant N.Accumulator := N.Weighted_Sum (W, X, B);
   begin
      Expect ("half by terms", Post, Want);
      Expect ("half is one half", Post, N.One / Two);
      Expect ("half relu", N.Fire (Post, N.ReLU), N.One / Two);
      Expect ("half hard-tanh", N.Fire (Post, N.Hard_Tanh), N.One / Two);
   end;

   --  A first index other than 1 fails the precondition.
   declare
      W : constant N.Weight_Vector (2 .. 3) := (others => 0);
      X : constant N.Input_Vector (2 .. 3) := (others => 0);
      Unused : N.Accumulator;
   begin
      Unused := N.Weighted_Sum (W, X, 0);
      Fail ("bad index did not raise");
   exception
      when Ada.Assertions.Assertion_Error =>
         Mark;
   end;

   --  Two lengths that differ fail the precondition.
   declare
      W : constant N.Weight_Vector (1 .. 2) := (others => 0);
      X : constant N.Input_Vector (1 .. 3) := (others => 0);
      Unused : N.Accumulator;
   begin
      Unused := N.Weighted_Sum (W, X, 0);
      Fail ("length mismatch did not raise");
   exception
      when Ada.Assertions.Assertion_Error =>
         Mark;
   end;

   --  Hand-set XOR. Hidden layer, then one output neuron.
   --  Inputs are the real numbers 0 and 1. Hidden outputs that
   --  feed the next layer are divided by Scale, and the
   --  remainder is 0, so that step does not round.
   --
   --  Hidden 1: weights 1, 1, bias 0, ReLU.
   --  Hidden 2: weights 1, 1, bias -1, ReLU.
   --  Output:   weights 1, -2, bias 0, ReLU.
   --  Points (0,0), (1,0), (0,1), (1,1) give 0, 1, 1, 0.
   declare
      type Point is record
         A, B : N.Signal;
      end record;
      Points : constant array (1 .. 4) of Point :=
        ((0, 0), (One_S, 0), (0, One_S), (One_S, One_S));
      Wanted : constant array (1 .. 4) of N.Accumulator :=
        (0, N.One, N.One, 0);
      Hidden : N.Layer (1 .. 2);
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
      for P in Points'Range loop
         declare
            X : constant N.Input_Vector (1 .. 2) :=
              (Points (P).A, Points (P).B);
            H : constant N.Output_Vector := N.Layer_Out (Hidden, X);
            OX : constant N.Input_Vector (1 .. 2) :=
              (Narrow (H (1)), Narrow (H (2)));
            Out_L : N.Layer (1 .. 1);
            Y : N.Output_Vector (1 .. 1);
         begin
            Out_L (1) :=
              (Count => 2,
               Weight => (1 => One_S, 2 => Neg_2, others => 0),
               Bias => 0,
               Kind => N.ReLU);
            Y := N.Layer_Out (Out_L, OX);
            Expect ("xor" & Integer'Image (P), Y (1), Wanted (P));
            Mark;
            if H (1) /= N.Fire
              (N.Weighted_Sum (Hidden (1).Weight (1 .. 2), X, 0), N.ReLU)
            then
               Fail ("layer neuron 1");
            end if;
         end;
      end loop;
   end;

   --  The page's opening sliders. Real sum 1/4, ReLU keeps it.
   AI_Amplifier.Neuron.Demo.Run;
   declare
      Sum_Line : constant String := Sum_Text;
      Out_Line : constant String := Out_Text;
   begin
      Mark;
      if Sum_Line'Length < 4 or else Sum_Line (1 .. 4) /= "0.25" then
         Fail ("page sum " & Sum_Line);
      end if;
      Mark;
      if Out_Line'Length < 4 or else Out_Line (1 .. 4) /= "0.25" then
         Fail ("page out " & Out_Line);
      end if;
   end;

   --  A bad slider is ignored. Hard-tanh of a real -2 is -1.
   AI_Amplifier.Neuron.Demo.Set_Input (1, 0);
   AI_Amplifier.Neuron.Demo.Set_Input (2, 0);
   AI_Amplifier.Neuron.Demo.Set_Input (3, 4);
   AI_Amplifier.Neuron.Demo.Set_Weight (1, 0);
   AI_Amplifier.Neuron.Demo.Set_Weight (2, 0);
   AI_Amplifier.Neuron.Demo.Set_Bias (-32);
   AI_Amplifier.Neuron.Demo.Set_Bias (10_000);
   AI_Amplifier.Neuron.Demo.Set_Kind (1);
   AI_Amplifier.Neuron.Demo.Set_Kind (9);
   AI_Amplifier.Neuron.Demo.Run;
   declare
      Out_Line : constant String := Out_Text;
      Sum_Line : constant String := Sum_Text;
   begin
      Mark;
      if Sum_Line'Length < 2 or else Sum_Line (1 .. 2) /= "-2" then
         Fail ("page bias sum " & Sum_Line);
      end if;
      Mark;
      if Out_Line'Length < 2 or else Out_Line (1 .. 2) /= "-1" then
         Fail ("page hard-tanh " & Out_Line);
      end if;
      Mark;
      if AI_Amplifier.Neuron.Demo.Sum_Byte (0) /= 0 then
         Fail ("sum byte clamp");
      end if;
   end;

   if Failures = 0 then
      IO.Put_Line ("cases neuron_test" & Cases'Image);
      IO.Put_Line ("neuron ok");
   else
      IO.Put_Line ("neuron failed" & Natural'Image (Failures));
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Neuron_Test;
