package body Ds.State is

   function Held (G : Game; S : Side; X : Good) return Amount is
      Sum : Long_Long_Integer := 0;
   begin
      for D of G.Depots loop
         if D.Used and then D.Owner = S then
            Sum := Sum + Long_Long_Integer (D.Held (X));
         end if;
      end loop;
      return Amount (Sum);
   end Held;

   function Balanced (G : Game) return Boolean is
   begin
      for S in Side loop
         for X in Good loop
            if Long_Long_Integer (G.Book (S).Start (X))
              + Long_Long_Integer (G.Book (S).Inflow (X))
              /= Long_Long_Integer (Held (G, S, X))
              + Long_Long_Integer (G.Book (S).Consumed (X))
              + Long_Long_Integer (G.Book (S).Lost (X))
            then
               return False;
            end if;
         end loop;
      end loop;
      return True;
   end Balanced;

   Offset : constant Unsigned_64 := 16#CBF2_9CE4_8422_2325#;
   Prime  : constant Unsigned_64 := 16#0000_0100_0000_01B3#;

   procedure Mix (H : in out Unsigned_64; V : Unsigned_64) is
      W : Unsigned_64 := V;
   begin
      for I in 1 .. 8 loop
         H := (H xor (W and 16#FF#)) * Prime;
         W := Shift_Right (W, 8);
      end loop;
   end Mix;

   procedure Mix (H : in out Unsigned_64; V : Long_Long_Integer) is
   begin
      Mix (H, Unsigned_64'Mod (V));
   end Mix;

   procedure Mix_Stock (H : in out Unsigned_64; S : Stock) is
   begin
      for X in Good loop
         Mix (H, Long_Long_Integer (S (X)));
      end loop;
   end Mix_Stock;

   function Hash (G : Game) return Unsigned_64 is
      H : Unsigned_64 := Offset;
   begin
      Mix (H, Long_Long_Integer (G.Hexes));
      Mix (H, Long_Long_Integer (G.Day));
      Mix (H, Long_Long_Integer (G.Week));
      Mix (H, Unsigned_64 (Ds.Dice.State_Of (G.Dice)));
      Mix (H, Unsigned_64 (Ds.Dice.Draws (G.Dice)));
      for U of G.Units loop
         Mix (H, Long_Long_Integer (Boolean'Pos (U.Used)));
         if U.Used then
            Mix (H, Long_Long_Integer (Side'Pos (U.Owner)));
            Mix (H, Long_Long_Integer (U.Hex));
            Mix (H, Long_Long_Integer (U.Men));
            Mix (H, Long_Long_Integer (U.Soft));
            Mix (H, Long_Long_Integer (U.Tanks));
            Mix (H, Long_Long_Integer (U.Guns));
            Mix (H, Long_Long_Integer (Boolean'Pos (U.Moved)));
            Mix_Stock (H, U.Short);
         end if;
      end loop;
      for D of G.Depots loop
         Mix (H, Long_Long_Integer (Boolean'Pos (D.Used)));
         if D.Used then
            Mix (H, Long_Long_Integer (Side'Pos (D.Owner)));
            Mix (H, Long_Long_Integer (D.Hex));
            Mix_Stock (H, D.Held);
         end if;
      end loop;
      for S in Side loop
         Mix_Stock (H, G.Book (S).Start);
         Mix_Stock (H, G.Book (S).Inflow);
         Mix_Stock (H, G.Book (S).Consumed);
         Mix_Stock (H, G.Book (S).Lost);
      end loop;
      return H;
   end Hash;

end Ds.State;
