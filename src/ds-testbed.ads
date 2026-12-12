--  The step-1 test scenario (docs/SYSTEM.md 9 item 1): three hexes, a port
--  depot and a forward supply point for the Axis, one supply point for the
--  Commonwealth, one formation per side, weekly stores, three stages of
--  water, fuel and ammunition, weekly losses. Movement and combat are
--  dice-driven stand-ins until the real modules exist; they only exercise
--  consumption. Every number comes from the data table.
with Ds.Data;
with Ds.Types; use Ds.Types;
with Ds.State; use Ds.State;
with Interfaces; use Interfaces;

package Ds.Testbed with Pure is

   --  Scenario plan: constant for the run, so it is not part of the hash.
   type Plan is record
      Axis_Arrival    : Stock := No_Stock;  --  per week at the Axis port
      Cw_Arrival      : Stock := No_Stock;  --  per week at the CW point
      Forward_Share   : Percent := 0;       --  port -> forward per week
      Move_Max_Hexes  : Natural := 0;
      Fight_From_D66  : Natural := 66;
   end record;

   Port_Depot    : constant Depot_Id := 1;
   Forward_Depot : constant Depot_Id := 2;
   Cw_Depot      : constant Depot_Id := 3;
   Axis_Unit     : constant Unit_Id := 1;
   Cw_Unit       : constant Unit_Id := 2;

   Lookup_Count : constant := 53;
   subtype Lookup_Index is Natural range 0 .. Lookup_Count;

   --  Reads every value; on the first missing, mistyped or out-of-range
   --  value Result names it and Failed_Lookup gives its number (see
   --  Lookup_Name). Nothing is defaulted.
   procedure Setup
     (G : out Game; P : out Plan; T : Ds.Data.Table; Seed : Unsigned_32;
      Result : out Ds.Data.Status; Failed_Lookup : out Lookup_Index);

   function Lookup_Name (N : Lookup_Index) return String;

   --  One week: weekly losses, arrivals, forward transfer, stores issue,
   --  then three stages of movement (fuel), water and firing (ammunition).
   procedure Run_Week (G : in out Game; P : Plan)
     with Post => Ds.State.Balanced (G);

end Ds.Testbed;
