package body AI_Amplifier.Neuron.Demo
  with SPARK_Mode => Off
is

   --  The page opens here: inputs 1 and 1/2, weights 1 and -1,
   --  bias -1/4, ReLU. The real weighted sum is 1/4.
   --  Text is written one character at a time into a fixed
   --  buffer. A slice of run-time length would need a secondary
   --  stack, and this wasm runtime has none.
   Step : constant := Scale / 16;

   subtype Step_Count is Integer range -8 * 16 .. 8 * 16;

   Inputs  : array (1 .. 2) of Step_Count := (16, 8);
   Weights : array (1 .. 2) of Step_Count := (16, -16);
   Bias_S  : Step_Count := -4;
   Kind_N  : Integer := 0;

   Sum_Text : String (1 .. 80) := (others => ' ');
   Sum_Last : Natural := 0;
   Out_Text : String (1 .. 80) := (others => ' ');
   Out_Last : Natural := 0;

   function In_Steps (Value : Integer) return Boolean is
     (Value in Step_Count);

   function To_Signal (Value : Step_Count) return Signal is
     (Signal (Value * Step));

   procedure Put
     (Buf  : in out String;
      Last : in out Natural;
      Ch   : Character)
   is
   begin
      if Last >= Buf'Last then
         return;
      end if;
      Last := Last + 1;
      Buf (Last) := Ch;
   end Put;

   procedure Put_Acc
     (Buf   : in out String;
      Last  : in out Natural;
      Value : Accumulator)
   is
      Mag  : Accumulator := (if Value < 0 then -Value else Value);
      Digs : String (1 .. 24) := (others => '0');
      N    : Natural := 0;
   begin
      if Value < 0 then
         Put (Buf, Last, '-');
      end if;
      if Mag = 0 then
         Put (Buf, Last, '0');
         return;
      end if;
      while Mag > 0 and then N < Digs'Last loop
         N := N + 1;
         Digs (N) :=
           Character'Val
             (Character'Pos ('0') + Integer (Mag rem 10));
         Mag := Mag / 10;
      end loop;
      for I in reverse 1 .. N loop
         Put (Buf, Last, Digs (I));
      end loop;
   end Put_Acc;

   --  Decimal of Value / Scale**2, then a newline, then the
   --  unreduced fraction. A terminating decimal is exact.
   procedure Write_Picture
     (Buf   : in out String;
      Last  : out Natural;
      Value : Accumulator)
   is
      Scale_2 : constant Accumulator :=
        Accumulator (Scale) * Accumulator (Scale);
      Negative : constant Boolean := Value < 0;
      Mag : constant Accumulator :=
        (if Negative then -Value else Value);
      Whole : constant Accumulator := Mag / Scale_2;
      Frac : Accumulator := Mag rem Scale_2;
      Digs : String (1 .. 12) := (others => '0');
      Count : Natural := 0;
      Used : Natural := 0;
      Cursor : Natural := 0;
   begin
      Buf := (others => ' ');
      if Negative and then Value /= 0 then
         Put (Buf, Cursor, '-');
      end if;
      Put_Acc (Buf, Cursor, Whole);
      while Frac /= 0 and then Count < Digs'Last loop
         Frac := Frac * 10;
         Count := Count + 1;
         Digs (Count) :=
           Character'Val
             (Character'Pos ('0') + Integer (Frac / Scale_2));
         Frac := Frac rem Scale_2;
      end loop;
      Used := Count;
      while Used > 0 and then Digs (Used) = '0' loop
         Used := Used - 1;
      end loop;
      if Used > 0 and then Frac = 0 then
         Put (Buf, Cursor, '.');
         for I in 1 .. Used loop
            Put (Buf, Cursor, Digs (I));
         end loop;
      end if;
      Put (Buf, Cursor, ASCII.LF);
      Put_Acc (Buf, Cursor, Value);
      Put (Buf, Cursor, '/');
      Put_Acc (Buf, Cursor, Scale_2);
      Last := Cursor;
   end Write_Picture;

   procedure Set_Input (Index : Integer; Sixteenths : Integer) is
   begin
      if Index in 1 .. 2 and then In_Steps (Sixteenths) then
         Inputs (Index) := Sixteenths;
      end if;
   end Set_Input;

   procedure Set_Weight (Index : Integer; Sixteenths : Integer) is
   begin
      if Index in 1 .. 2 and then In_Steps (Sixteenths) then
         Weights (Index) := Sixteenths;
      end if;
   end Set_Weight;

   procedure Set_Bias (Sixteenths : Integer) is
   begin
      if In_Steps (Sixteenths) then
         Bias_S := Sixteenths;
      end if;
   end Set_Bias;

   procedure Set_Kind (Kind : Integer) is
   begin
      if Kind = 0 or else Kind = 1 then
         Kind_N := Kind;
      end if;
   end Set_Kind;

   procedure Run is
      W : constant Weight_Vector (1 .. 2) :=
        (To_Signal (Weights (1)), To_Signal (Weights (2)));
      X : constant Input_Vector (1 .. 2) :=
        (To_Signal (Inputs (1)), To_Signal (Inputs (2)));
      B : constant Signal := To_Signal (Bias_S);
      Post : constant Accumulator := Weighted_Sum (W, X, B);
      Kind : constant Activation_Kind :=
        (if Kind_N = 0 then ReLU else Hard_Tanh);
      Output : constant Accumulator := Fire (Post, Kind);
   begin
      Write_Picture (Sum_Text, Sum_Last, Post);
      Write_Picture (Out_Text, Out_Last, Output);
   end Run;

   function Byte_At
     (Text : String;
      Last : Natural;
      Index : Integer) return Integer
   is
   begin
      if Index < 1 or else Index > Last or else Index > Text'Last then
         return 0;
      end if;
      return Character'Pos (Text (Index));
   end Byte_At;

   function Sum_Length return Integer is (Sum_Last);

   function Sum_Byte (Index : Integer) return Integer is
     (Byte_At (Sum_Text, Sum_Last, Index));

   function Out_Length return Integer is (Out_Last);

   function Out_Byte (Index : Integer) return Integer is
     (Byte_At (Out_Text, Out_Last, Index));

end AI_Amplifier.Neuron.Demo;
