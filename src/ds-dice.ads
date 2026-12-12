--  Seeded integer dice (docs/SYSTEM.md 1.3, 5.0). SplitMix32-style mixing on
--  a 32-bit counter; draws are unbiased by rejection, so native and wasm
--  give the same rolls for the same seed.
with Interfaces; use Interfaces;

package Ds.Dice with Pure is

   type Stream is private;

   function Seeded (Value : Unsigned_32) return Stream;

   procedure Next (S : in out Stream; Value : out Unsigned_32);

   --  1 .. Sides, uniform.
   procedure Roll (S : in out Stream; Sides : Positive; Value : out Positive)
     with Post => Value <= Sides;

   subtype Sum_2d6 is Integer range 2 .. 12;
   procedure Roll_2d6_Sum (S : in out Stream; Value : out Sum_2d6);

   --  Two dice read in order: tens digit then ones digit, 11 .. 66.
   subtype D66 is Integer range 11 .. 66;
   procedure Roll_D66 (S : in out Stream; Value : out D66)
     with Post => Value mod 10 in 1 .. 6;

   subtype Percent_Roll is Integer range 1 .. 100;
   procedure Roll_Percent (S : in out Stream; Value : out Percent_Roll);

   function State_Of (S : Stream) return Unsigned_32;
   function Draws (S : Stream) return Unsigned_32;

private
   type Stream is record
      State : Unsigned_32 := 0;
      Count : Unsigned_32 := 0;
   end record;
end Ds.Dice;
