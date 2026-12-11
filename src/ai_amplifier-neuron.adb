package body AI_Amplifier.Neuron
  with SPARK_Mode
is

   function Weighted_Sum
     (W : Weight_Vector;
      X : Input_Vector;
      B : Signal) return Accumulator
   is
      Acc : Accumulator := 0;
   begin
      for I in 1 .. W'Length loop
         Acc := Acc + Accumulator (W (I)) * Accumulator (X (I));
         pragma Loop_Invariant (Acc = Product_Sum (W, X, I));
         pragma Loop_Invariant
           (abs Acc <= Accumulator (I) * Max_Product);
      end loop;
      pragma Assert (Acc = Product_Sum (W, X, W'Length));
      return Acc + Accumulator (B) * Accumulator (Scale);
   end Weighted_Sum;

   function Fire
     (Post : Accumulator;
      Kind : Activation_Kind) return Accumulator
   is
   begin
      case Kind is
         when ReLU =>
            if Post > 0 then
               return Post;
            end if;
            return 0;
         when Hard_Tanh =>
            if Post > One then
               return One;
            elsif Post < -One then
               return -One;
            else
               return Post;
            end if;
      end case;
   end Fire;

   function Layer_Out
     (L : Layer;
      X : Input_Vector) return Output_Vector
   is
      Result : Output_Vector (L'Range) := (others => 0);
   begin
      for U in L'Range loop
         Result (U) :=
           Fire
             (Weighted_Sum
                (L (U).Weight (1 .. L (U).Count), X, L (U).Bias),
              L (U).Kind);
         pragma Loop_Invariant
           (for all J in L'Range =>
              (if J <= U then
                 Result (J) =
                   Fire
                     (Weighted_Sum
                        (L (J).Weight (1 .. L (J).Count), X, L (J).Bias),
                      L (J).Kind)
               else
                 Result (J) = 0));
      end loop;
      return Result;
   end Layer_Out;

end AI_Amplifier.Neuron;
