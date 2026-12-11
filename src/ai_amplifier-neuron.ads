--  One fixed-point neuron, and a layer of them.
--
--  A value is an integer. Scale is 2**16, so the integer N stands
--  for the real number N / 2**16. Signal is the type of a weight,
--  an input, or a bias, and its range is the real interval [-8, 8].
--  Max_Inputs is 32, the same limit as Tensors.Max_Extent. This
--  package does not depend on Tensors. The test checks the two
--  limits are equal.
--
--  Weighted_Sum multiplies in a 64-bit accumulator. The product
--  of two Signals is in units of 1/2**32. The bias is in units of
--  1/2**16, so it is multiplied by Scale before it is added. The
--  post says the result is that sum. The sum is not rounded.
--
--  Fire applies ReLU or hard-tanh to that sum. Both are exact on
--  this representation: ReLU keeps a positive sum and replaces any
--  other sum with 0, and hard-tanh clamps to the accumulator values
--  of -1 and 1. There is no sigmoid.
--
--  Layer_Out runs Fire on Weighted_Sum for every neuron. The post
--  is that fact, one index at a time.
--
--  Global => null is the flow contract. The result depends only on
--  the arguments. That is no hidden state.
package AI_Amplifier.Neuron
  with SPARK_Mode
is

   pragma Assertion_Policy (Pre => Check, Post => Check);

   Scale : constant := 2 ** 16;

   --  Real bound 8.0, in the same units as Signal.
   Bound : constant := 8 * Scale;

   Max_Inputs : constant := 32;

   Max_Product_N : constant := Bound * Bound;

   --  Thirty-two extreme products, plus an extreme bias brought
   --  up to the product scale. The accumulator type stops there,
   --  so a sum inside the precondition cannot overflow it.
   Max_Abs_Sum : constant :=
     Max_Inputs * Max_Product_N + Bound * Scale;

   type Signal is range -Bound .. Bound;

   type Accumulator is range -Max_Abs_Sum .. Max_Abs_Sum;

   Max_Product : constant Accumulator := Accumulator (Max_Product_N);

   --  Real 1.0 on the product scale (Scale * Scale).
   One : constant Accumulator :=
     Accumulator (Scale) * Accumulator (Scale);

   subtype Input_Count is Natural range 0 .. Max_Inputs;

   type Weight_Vector is array (Positive range <>) of Signal;

   type Input_Vector is array (Positive range <>) of Signal;

   type Activation_Kind is (ReLU, Hard_Tanh);

   type Neuron is record
      Count  : Input_Count := 0;
      Weight : Weight_Vector (1 .. Max_Inputs) := (others => 0);
      Bias   : Signal := 0;
      Kind   : Activation_Kind := ReLU;
   end record;

   type Layer is array (Positive range <>) of Neuron;

   type Output_Vector is array (Positive range <>) of Accumulator;

   --  The exact sum of the first Last products. Last = 0 is 0.
   --  Ghost: the executable sum is Weighted_Sum.
   function Product_Sum
     (W    : Weight_Vector;
      X    : Input_Vector;
      Last : Natural) return Accumulator
   is
     (if Last = 0 then Accumulator'(0)
      else Product_Sum (W, X, Last - 1)
           + Accumulator (W (Last)) * Accumulator (X (Last)))
   with
     Ghost,
     Global => null,
     Pre =>
       W'First = 1
       and then X'First = 1
       and then W'Last = X'Last
       and then W'Last >= 0
       and then W'Last <= Max_Inputs
       and then W'Length = W'Last
       and then Last <= W'Last,
     Subprogram_Variant => (Decreases => Last),
     Post =>
       abs Product_Sum'Result <= Accumulator (Last) * Max_Product;

   --  Exact sum of the products, plus the bias on the product
   --  scale. Indexes run from 1 through the shared length, which
   --  is at most Max_Inputs. An empty list contributes only the
   --  bias.
   function Weighted_Sum
     (W : Weight_Vector;
      X : Input_Vector;
      B : Signal) return Accumulator
   with
     Global => null,
     Pre =>
       W'First = 1
       and then X'First = 1
       and then W'Last = X'Last
       and then W'Last >= 0
       and then W'Last <= Max_Inputs
       and then W'Length = W'Last,
     Post =>
       Weighted_Sum'Result =
         Product_Sum (W, X, W'Length)
         + Accumulator (B) * Accumulator (Scale);

   --  ReLU's result is in 0 .. max(Post, 0). Hard-tanh's result
   --  is in -One .. One. Both equalities are exact.
   function Fire
     (Post : Accumulator;
      Kind : Activation_Kind) return Accumulator
   with
     Global => null,
     Post =>
       (if Kind = ReLU then
          Fire'Result = (if Post > 0 then Post else 0)
          and then Fire'Result >= 0
          and then Fire'Result <= (if Post > 0 then Post else 0)
        else
          Fire'Result =
            (if Post > One then One
             elsif Post < -One then -One
             else Post)
          and then Fire'Result >= -One
          and then Fire'Result <= One);

   --  One output per neuron, in the layer's index order. Each
   --  output is Fire of that neuron's weighted sum on X.
   function Layer_Out
     (L : Layer;
      X : Input_Vector) return Output_Vector
   with
     Global => null,
     Pre =>
       X'First = 1
       and then X'Last = X'Length
       and then X'Length <= Max_Inputs
       and then L'First = 1
       and then (for all U in L'Range => L (U).Count = X'Length),
     Post =>
       Layer_Out'Result'First = L'First
       and then Layer_Out'Result'Last = L'Last
       and then
         (for all U in L'Range =>
            Layer_Out'Result (U) =
              Fire
                (Weighted_Sum
                   (L (U).Weight (1 .. L (U).Count), X, L (U).Bias),
                 L (U).Kind));

end AI_Amplifier.Neuron;
