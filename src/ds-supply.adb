with Ds.Calendar; use type Ds.Calendar.Day_Number;

package body Ds.Supply is

   subtype Big is Long_Long_Integer;

   procedure Place_Depot
     (G : in out Game; D : Depot_Id; Owner : Side; Hex : Hex_Id;
      Initial : Stock) is
   begin
      G.Depots (D) := (Used => True, Owner => Owner, Hex => Hex,
                       Held => Initial);
      for X in Good loop
         G.Book (Owner).Start (X) := G.Book (Owner).Start (X) + Initial (X);
      end loop;
   end Place_Depot;

   procedure Place_Unit
     (G : in out Game; U : Unit_Id; Owner : Side; Hex : Hex_Id;
      Men, Soft, Tanks, Guns : Natural) is
   begin
      G.Units (U) := (Used => True, Owner => Owner, Hex => Hex, Men => Men,
                      Soft => Soft, Tanks => Tanks, Guns => Guns,
                      Moved => False, Short => No_Stock);
   end Place_Unit;

   procedure Deliver (G : in out Game; D : Depot_Id; X : Good; Qty : Amount)
   is
      S : constant Side := G.Depots (D).Owner;
   begin
      G.Depots (D).Held (X) := G.Depots (D).Held (X) + Qty;
      G.Book (S).Inflow (X) := G.Book (S).Inflow (X) + Qty;
   end Deliver;

   procedure Transfer
     (G : in out Game; From, To : Depot_Id; X : Good; Qty : Amount) is
   begin
      G.Depots (From).Held (X) := G.Depots (From).Held (X) - Qty;
      G.Depots (To).Held (X) := G.Depots (To).Held (X) + Qty;
   end Transfer;

   procedure Draw (G : in out Game; U : Unit_Id; X : Good; Need : Amount) is
      S    : constant Side := G.Units (U).Owner;
      Left : Amount := Need;
      Take : Amount;
   begin
      for D in Depot_Id loop
         exit when Left = 0;
         if G.Depots (D).Used and then G.Depots (D).Owner = S
           and then G.Depots (D).Hex = G.Units (U).Hex
         then
            Take := Amount'Min (Left, G.Depots (D).Held (X));
            G.Depots (D).Held (X) := G.Depots (D).Held (X) - Take;
            G.Book (S).Consumed (X) := G.Book (S).Consumed (X) + Take;
            Left := Left - Take;
         end if;
      end loop;
      G.Units (U).Short (X) := G.Units (U).Short (X) + Left;
   end Draw;

   function Week_Days (R : Rates) return Positive is
      N : Positive := R.Stage_Days (1);
   begin
      for S in 2 .. Stage_No'Last loop
         N := N + R.Stage_Days (S);
      end loop;
      return N;
   end Week_Days;

   function Stores_Need (R : Rates; U : Unit_Rec) return Amount is
     (Amount (Big (U.Men) * Big (R.Stores_Man_Day (U.Owner))
              * Big (Week_Days (R))));

   function Water_Need (R : Rates; U : Unit_Rec; S : Stage_No) return Amount
   is
      Vehicles : constant Big :=
        (if U.Moved then Big (U.Soft) + Big (U.Tanks) else 0);
   begin
      return Amount
        ((Big (U.Men) * Big (R.Water_Man_Day (U.Owner))
          + Vehicles * Big (R.Water_Vehicle_Day (U.Owner)))
         * Big (R.Stage_Days (S)));
   end Water_Need;

   function Fuel_Need (R : Rates; U : Unit_Rec; Km : Natural) return Amount is
     (Amount ((Big (U.Soft) * Big (R.Fuel_Soft_Km)
               + Big (U.Tanks) * Big (R.Fuel_Tank_Km)) * Big (Km)));

   function Ammo_Need (R : Rates; U : Unit_Rec) return Amount is
     (Amount (Big (U.Guns) * Big (R.Ammo_Gun_Firing)
              + Big (U.Men) * Big (R.Ammo_Man_Firing)));

   function Loss_Percent (G : Game; S : Side) return Percent is
     (if G.Day >= G.R.Early_From and then G.Day <= G.R.Early_To
      then G.R.Early_Loss_Pct (S)
      else G.R.Loss_Pct (S));

   function Percent_Of (Qty : Amount; P : Percent) return Amount is
     (Amount (Big (Qty) * Big (P) / 100));

   --  fuel and water evaporate and spill.
   type Good_List is array (Positive range <>) of Good;
   Lossy : constant Good_List := [Water, Fuel];

   procedure Weekly_Losses (G : in out Game) is
      L : Amount;
   begin
      for D of G.Depots loop
         if D.Used then
            for X of Lossy loop
               L := Percent_Of (D.Held (X), Loss_Percent (G, D.Owner));
               D.Held (X) := D.Held (X) - L;
               G.Book (D.Owner).Lost (X) := G.Book (D.Owner).Lost (X) + L;
            end loop;
         end if;
      end loop;
   end Weekly_Losses;

   procedure Issue_Stores (G : in out Game) is
   begin
      for U in Unit_Id loop
         if G.Units (U).Used then
            Draw (G, U, Stores, Stores_Need (G.R, G.Units (U)));
         end if;
      end loop;
   end Issue_Stores;

end Ds.Supply;
