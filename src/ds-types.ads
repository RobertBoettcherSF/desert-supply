--  Core types (docs/SYSTEM.md 5.0). Every supply amount is in grams, held
--  in a 64-bit range that leaves room for "amount x percent" products.
package Ds.Types with Pure is

   type Side is (Axis, Commonwealth);
   type Role is (Supreme, Logistics, Rear_Area, Air, Front);
   type Good is (Water, Fuel, Ammo, Stores);
   type Source_Kind is (Manual, Hist, Own);

   Max_Amount : constant := 2**50;
   type Amount is range 0 .. Max_Amount;
   type Stock is array (Good) of Amount;
   No_Stock : constant Stock := [others => 0];

   Max_Hexes  : constant := 64;
   Max_Units  : constant := 32;
   Max_Depots : constant := 16;
   type Hex_Id is range 1 .. Max_Hexes;
   type Unit_Id is range 1 .. Max_Units;
   type Depot_Id is range 1 .. Max_Depots;

   Stages_Per_Week : constant := 3;
   type Stage_No is range 1 .. Stages_Per_Week;

   type Percent is range 0 .. 100;

end Ds.Types;
