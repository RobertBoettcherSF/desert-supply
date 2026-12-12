package body Ds.Dice is

   function Seeded (Value : Unsigned_32) return Stream is
     ((State => Value, Count => 0));

   procedure Next (S : in out Stream; Value : out Unsigned_32) is
      Z : Unsigned_32;
   begin
      S.State := S.State + 16#9E37_79B9#;
      S.Count := S.Count + 1;
      Z := S.State;
      Z := (Z xor Shift_Right (Z, 16)) * 16#85EB_CA6B#;
      Z := (Z xor Shift_Right (Z, 13)) * 16#C2B2_AE35#;
      Value := Z xor Shift_Right (Z, 16);
   end Next;

   procedure Roll (S : in out Stream; Sides : Positive; Value : out Positive)
   is
      N     : constant Unsigned_64 := Unsigned_64 (Sides);
      Span  : constant Unsigned_64 := 2**32;
      Limit : constant Unsigned_64 := Span - (Span mod N);
      Raw   : Unsigned_32;
   begin
      loop
         Next (S, Raw);
         exit when Unsigned_64 (Raw) < Limit;
      end loop;
      Value := Positive (Unsigned_64 (Raw) mod N + 1);
   end Roll;

   procedure Roll_2d6_Sum (S : in out Stream; Value : out Sum_2d6) is
      A, B : Positive;
   begin
      Roll (S, 6, A);
      Roll (S, 6, B);
      Value := A + B;
   end Roll_2d6_Sum;

   procedure Roll_D66 (S : in out Stream; Value : out D66) is
      Tens, Ones : Positive;
   begin
      Roll (S, 6, Tens);
      Roll (S, 6, Ones);
      Value := Tens * 10 + Ones;
   end Roll_D66;

   procedure Roll_Percent (S : in out Stream; Value : out Percent_Roll) is
      R : Positive;
   begin
      Roll (S, 100, R);
      Value := R;
   end Roll_Percent;

   function State_Of (S : Stream) return Unsigned_32 is (S.State);
   function Draws (S : Stream) return Unsigned_32 is (S.Count);

end Ds.Dice;
