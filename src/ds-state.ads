--  The whole game state of the logistics kernel and its hash
--  (docs/SYSTEM.md 5.0: FNV-1a over a canonical walk of the state).
with Interfaces; use Interfaces;
with Ds.Types; use Ds.Types;
with Ds.Dice;
with Ds.Calendar; use Ds.Calendar;

package Ds.State with Pure is

   type Side_Amount is array (Side) of Amount;
   type Side_Percent is array (Side) of Percent;
   type Stage_Days_Array is array (Stage_No) of Positive;

   --  Rates resolved from data/ once at setup; amounts are grams.
   type Rates is record
      Water_Man_Day     : Side_Amount := [others => 0];
      Water_Vehicle_Day : Side_Amount := [others => 0];
      Stores_Man_Day    : Side_Amount := [others => 0];
      Fuel_Soft_Km      : Amount := 0;
      Fuel_Tank_Km      : Amount := 0;
      Ammo_Gun_Firing   : Amount := 0;
      Ammo_Man_Firing   : Amount := 0;
      Loss_Pct          : Side_Percent := [others => 0];
      Early_Loss_Pct    : Side_Percent := [others => 0];
      Early_From        : Day_Number := 0;
      Early_To          : Day_Number := 0;
      Stage_Days        : Stage_Days_Array := [others => 1];
      Hex_Km            : Positive := 1;
   end record;

   type Unit_Rec is record
      Used     : Boolean := False;
      Owner    : Side := Axis;
      Hex      : Hex_Id := 1;
      Men      : Natural := 0;
      Soft     : Natural := 0;   --  soft-skinned vehicles
      Tanks    : Natural := 0;
      Guns     : Natural := 0;
      Moved    : Boolean := False;  --  in the current stage
      Short    : Stock := No_Stock; --  unmet need, accumulated
   end record;

   type Depot_Rec is record
      Used  : Boolean := False;
      Owner : Side := Axis;
      Hex   : Hex_Id := 1;
      Held  : Stock := No_Stock;
   end record;

   --  Per side and good: Start + Inflow = Held + Consumed + Lost.
   type Ledger is record
      Start, Inflow, Consumed, Lost : Stock := No_Stock;
   end record;

   type Unit_Array is array (Unit_Id) of Unit_Rec;
   type Depot_Array is array (Depot_Id) of Depot_Rec;
   type Ledger_Array is array (Side) of Ledger;

   type Game is record
      Hexes  : Natural := 0;
      Units  : Unit_Array;
      Depots : Depot_Array;
      Day    : Day_Number := 0;   --  first day of the current week
      Week   : Natural := 0;      --  weeks completed
      Book   : Ledger_Array;
      Dice   : Ds.Dice.Stream := Ds.Dice.Seeded (0);
      R      : Rates;
   end record;

   function Held (G : Game; S : Side; X : Good) return Amount;

   --  The bookkeeping identity of docs/SYSTEM.md 5.4 for every side and good.
   function Balanced (G : Game) return Boolean;

   function Hash (G : Game) return Unsigned_64;

end Ds.State;
