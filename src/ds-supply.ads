--  Depots, supply points and consumption (docs/SYSTEM.md 3 steps 4 and 7,
--  5.4). A depot holds stock; a depot is a supply point for the units of
--  its own side in its own hex, which draw from it. Unmet need is never
--  hidden or rounded away: it is added to the unit's Short stock.
with Ds.Types; use Ds.Types;
with Ds.State; use Ds.State;

package Ds.Supply with Pure is

   procedure Place_Depot
     (G : in out Game; D : Depot_Id; Owner : Side; Hex : Hex_Id;
      Initial : Stock)
     with Pre => not G.Depots (D).Used and then Natural (Hex) <= G.Hexes;

   procedure Place_Unit
     (G : in out Game; U : Unit_Id; Owner : Side; Hex : Hex_Id;
      Men, Soft, Tanks, Guns : Natural)
     with Pre => not G.Units (U).Used and then Natural (Hex) <= G.Hexes;

   --  Arrivals from outside the map (ports, later convoys): ledger inflow.
   procedure Deliver (G : in out Game; D : Depot_Id; X : Good; Qty : Amount)
     with Pre => G.Depots (D).Used;

   --  Between two depots of one side; the order must not ask for more
   --  than the source holds (an order, not a silent cap).
   procedure Transfer
     (G : in out Game; From, To : Depot_Id; X : Good; Qty : Amount)
     with Pre => G.Depots (From).Used and then G.Depots (To).Used
       and then G.Depots (From).Owner = G.Depots (To).Owner
       and then From /= To
       and then G.Depots (From).Held (X) >= Qty;

   --  Takes Need from the unit's supply points in depot order; what no
   --  depot can give is added to the unit's Short (X).
   procedure Draw (G : in out Game; U : Unit_Id; X : Good; Need : Amount)
     with Pre => G.Units (U).Used;

   function Week_Days (R : Rates) return Positive;

   --  Weekly stores issue (SYSTEM.md 3 step 4).
   function Stores_Need (R : Rates; U : Unit_Rec) return Amount;

   --  Water per stage: men always, vehicles only if they moved .
   function Water_Need (R : Rates; U : Unit_Rec; S : Stage_No) return Amount;

   function Fuel_Need (R : Rates; U : Unit_Rec; Km : Natural) return Amount;

   --  One firing of all guns and men .
   function Ammo_Need (R : Rates; U : Unit_Rec) return Amount;

   --  Loss percent for fuel and water held on the map in the week that
   --  starts on G.Day .
   function Loss_Percent (G : Game; S : Side) return Percent;

   --  P percent of Qty, rounded down (whole grams, rounded down).
   function Percent_Of (Qty : Amount; P : Percent) return Amount
     with Post => Percent_Of'Result <= Qty;

   procedure Weekly_Losses (G : in out Game);

   procedure Issue_Stores (G : in out Game);

end Ds.Supply;
