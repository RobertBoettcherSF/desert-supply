with Ds.Calendar; use Ds.Calendar;
with Ds.Dice;
with Ds.Supply; use Ds.Supply;

package body Ds.Testbed is

   use type Ds.Data.Error_Code;

   subtype Index is Positive range 1 .. Lookup_Count;
   subtype Value is Ds.Data.Value_Type;
   type Value_Array is array (Index) of Value;

   function Key_Of (N : Index) return Ds.Data.Name is
   begin
      case N is
         when 1 => return Ds.Data.Padded ("water_man_day");
         when 2 => return Ds.Data.Padded ("water_man_day");
         when 3 => return Ds.Data.Padded ("water_vehicle_day");
         when 4 => return Ds.Data.Padded ("water_vehicle_day");
         when 5 => return Ds.Data.Padded ("stores_man_day");
         when 6 => return Ds.Data.Padded ("stores_man_day");
         when 7 => return Ds.Data.Padded ("fuel_km");
         when 8 => return Ds.Data.Padded ("fuel_km");
         when 9 => return Ds.Data.Padded ("ammo_firing");
         when 10 => return Ds.Data.Padded ("ammo_firing");
         when 11 => return Ds.Data.Padded ("loss_week");
         when 12 => return Ds.Data.Padded ("loss_week");
         when 13 => return Ds.Data.Padded ("loss_week_early");
         when 14 => return Ds.Data.Padded ("loss_week_early");
         when 15 => return Ds.Data.Padded ("early_from");
         when 16 => return Ds.Data.Padded ("early_to");
         when 17 => return Ds.Data.Padded ("stage_days");
         when 18 => return Ds.Data.Padded ("stage_days");
         when 19 => return Ds.Data.Padded ("stage_days");
         when 20 => return Ds.Data.Padded ("hex_km");
         when 21 => return Ds.Data.Padded ("hexes");
         when 22 => return Ds.Data.Padded ("start_date");
         when 23 => return Ds.Data.Padded ("stock_water");
         when 24 => return Ds.Data.Padded ("stock_fuel");
         when 25 => return Ds.Data.Padded ("stock_ammo");
         when 26 => return Ds.Data.Padded ("stock_stores");
         when 27 => return Ds.Data.Padded ("stock_water");
         when 28 => return Ds.Data.Padded ("stock_fuel");
         when 29 => return Ds.Data.Padded ("stock_ammo");
         when 30 => return Ds.Data.Padded ("stock_stores");
         when 31 => return Ds.Data.Padded ("stock_water");
         when 32 => return Ds.Data.Padded ("stock_fuel");
         when 33 => return Ds.Data.Padded ("stock_ammo");
         when 34 => return Ds.Data.Padded ("stock_stores");
         when 35 => return Ds.Data.Padded ("arrival_water");
         when 36 => return Ds.Data.Padded ("arrival_fuel");
         when 37 => return Ds.Data.Padded ("arrival_ammo");
         when 38 => return Ds.Data.Padded ("arrival_stores");
         when 39 => return Ds.Data.Padded ("arrival_water");
         when 40 => return Ds.Data.Padded ("arrival_fuel");
         when 41 => return Ds.Data.Padded ("arrival_ammo");
         when 42 => return Ds.Data.Padded ("arrival_stores");
         when 43 => return Ds.Data.Padded ("forward_share");
         when 44 => return Ds.Data.Padded ("men");
         when 45 => return Ds.Data.Padded ("soft");
         when 46 => return Ds.Data.Padded ("tanks");
         when 47 => return Ds.Data.Padded ("guns");
         when 48 => return Ds.Data.Padded ("men");
         when 49 => return Ds.Data.Padded ("soft");
         when 50 => return Ds.Data.Padded ("tanks");
         when 51 => return Ds.Data.Padded ("guns");
         when 52 => return Ds.Data.Padded ("move_max_hexes");
         when 53 => return Ds.Data.Padded ("fight_from_d66");
      end case;
   end Key_Of;

   function Subject_Of (N : Index) return Ds.Data.Name is
   begin
      case N is
         when 1 => return Ds.Data.Padded ("axis");
         when 2 => return Ds.Data.Padded ("commonwealth");
         when 3 => return Ds.Data.Padded ("axis");
         when 4 => return Ds.Data.Padded ("commonwealth");
         when 5 => return Ds.Data.Padded ("axis");
         when 6 => return Ds.Data.Padded ("commonwealth");
         when 7 => return Ds.Data.Padded ("soft");
         when 8 => return Ds.Data.Padded ("tank");
         when 9 => return Ds.Data.Padded ("gun");
         when 10 => return Ds.Data.Padded ("man");
         when 11 => return Ds.Data.Padded ("axis");
         when 12 => return Ds.Data.Padded ("commonwealth");
         when 13 => return Ds.Data.Padded ("axis");
         when 14 => return Ds.Data.Padded ("commonwealth");
         when 15 => return Ds.Data.Padded ("all");
         when 16 => return Ds.Data.Padded ("all");
         when 17 => return Ds.Data.Padded ("stage_1");
         when 18 => return Ds.Data.Padded ("stage_2");
         when 19 => return Ds.Data.Padded ("stage_3");
         when 20 => return Ds.Data.Padded ("all");
         when 21 => return Ds.Data.Padded ("all");
         when 22 => return Ds.Data.Padded ("all");
         when 23 => return Ds.Data.Padded ("axis_port");
         when 24 => return Ds.Data.Padded ("axis_port");
         when 25 => return Ds.Data.Padded ("axis_port");
         when 26 => return Ds.Data.Padded ("axis_port");
         when 27 => return Ds.Data.Padded ("axis_forward");
         when 28 => return Ds.Data.Padded ("axis_forward");
         when 29 => return Ds.Data.Padded ("axis_forward");
         when 30 => return Ds.Data.Padded ("axis_forward");
         when 31 => return Ds.Data.Padded ("cw_point");
         when 32 => return Ds.Data.Padded ("cw_point");
         when 33 => return Ds.Data.Padded ("cw_point");
         when 34 => return Ds.Data.Padded ("cw_point");
         when 35 => return Ds.Data.Padded ("axis_port");
         when 36 => return Ds.Data.Padded ("axis_port");
         when 37 => return Ds.Data.Padded ("axis_port");
         when 38 => return Ds.Data.Padded ("axis_port");
         when 39 => return Ds.Data.Padded ("cw_point");
         when 40 => return Ds.Data.Padded ("cw_point");
         when 41 => return Ds.Data.Padded ("cw_point");
         when 42 => return Ds.Data.Padded ("cw_point");
         when 43 => return Ds.Data.Padded ("axis_port");
         when 44 => return Ds.Data.Padded ("axis_unit");
         when 45 => return Ds.Data.Padded ("axis_unit");
         when 46 => return Ds.Data.Padded ("axis_unit");
         when 47 => return Ds.Data.Padded ("axis_unit");
         when 48 => return Ds.Data.Padded ("cw_unit");
         when 49 => return Ds.Data.Padded ("cw_unit");
         when 50 => return Ds.Data.Padded ("cw_unit");
         when 51 => return Ds.Data.Padded ("cw_unit");
         when 52 => return Ds.Data.Padded ("all");
         when 53 => return Ds.Data.Padded ("all");
      end case;
   end Subject_Of;

   function Unit_Of (N : Index) return Ds.Data.Unit_Name is
   begin
      case N is
         when 1 => return Ds.Data.Padded_Unit ("g");
         when 2 => return Ds.Data.Padded_Unit ("g");
         when 3 => return Ds.Data.Padded_Unit ("g");
         when 4 => return Ds.Data.Padded_Unit ("g");
         when 5 => return Ds.Data.Padded_Unit ("g");
         when 6 => return Ds.Data.Padded_Unit ("g");
         when 7 => return Ds.Data.Padded_Unit ("g");
         when 8 => return Ds.Data.Padded_Unit ("g");
         when 9 => return Ds.Data.Padded_Unit ("g");
         when 10 => return Ds.Data.Padded_Unit ("g");
         when 11 => return Ds.Data.Padded_Unit ("pct");
         when 12 => return Ds.Data.Padded_Unit ("pct");
         when 13 => return Ds.Data.Padded_Unit ("pct");
         when 14 => return Ds.Data.Padded_Unit ("pct");
         when 15 => return Ds.Data.Padded_Unit ("yyyymmdd");
         when 16 => return Ds.Data.Padded_Unit ("yyyymmdd");
         when 17 => return Ds.Data.Padded_Unit ("day");
         when 18 => return Ds.Data.Padded_Unit ("day");
         when 19 => return Ds.Data.Padded_Unit ("day");
         when 20 => return Ds.Data.Padded_Unit ("km");
         when 21 => return Ds.Data.Padded_Unit ("count");
         when 22 => return Ds.Data.Padded_Unit ("yyyymmdd");
         when 23 => return Ds.Data.Padded_Unit ("kg");
         when 24 => return Ds.Data.Padded_Unit ("kg");
         when 25 => return Ds.Data.Padded_Unit ("kg");
         when 26 => return Ds.Data.Padded_Unit ("kg");
         when 27 => return Ds.Data.Padded_Unit ("kg");
         when 28 => return Ds.Data.Padded_Unit ("kg");
         when 29 => return Ds.Data.Padded_Unit ("kg");
         when 30 => return Ds.Data.Padded_Unit ("kg");
         when 31 => return Ds.Data.Padded_Unit ("kg");
         when 32 => return Ds.Data.Padded_Unit ("kg");
         when 33 => return Ds.Data.Padded_Unit ("kg");
         when 34 => return Ds.Data.Padded_Unit ("kg");
         when 35 => return Ds.Data.Padded_Unit ("kg");
         when 36 => return Ds.Data.Padded_Unit ("kg");
         when 37 => return Ds.Data.Padded_Unit ("kg");
         when 38 => return Ds.Data.Padded_Unit ("kg");
         when 39 => return Ds.Data.Padded_Unit ("kg");
         when 40 => return Ds.Data.Padded_Unit ("kg");
         when 41 => return Ds.Data.Padded_Unit ("kg");
         when 42 => return Ds.Data.Padded_Unit ("kg");
         when 43 => return Ds.Data.Padded_Unit ("pct");
         when 44 => return Ds.Data.Padded_Unit ("count");
         when 45 => return Ds.Data.Padded_Unit ("count");
         when 46 => return Ds.Data.Padded_Unit ("count");
         when 47 => return Ds.Data.Padded_Unit ("count");
         when 48 => return Ds.Data.Padded_Unit ("count");
         when 49 => return Ds.Data.Padded_Unit ("count");
         when 50 => return Ds.Data.Padded_Unit ("count");
         when 51 => return Ds.Data.Padded_Unit ("count");
         when 52 => return Ds.Data.Padded_Unit ("count");
         when 53 => return Ds.Data.Padded_Unit ("d66");
      end case;
   end Unit_Of;

   function Lookup_Name (N : Lookup_Index) return String is
     (if N = 0 then "none"
      else Ds.Data.Trimmed (Key_Of (N)) & "/"
           & Ds.Data.Trimmed (Subject_Of (N)));

   --  Upper bound of each value; the lower bound is 0 unless Low says more.
   function High_Of (N : Index) return Value is
   begin
      case N is
         when 1 .. 10 => return 10_000_000;          --  grams per item
         when 11 .. 14 | 43 => return 100;           --  percent
         when 15 | 16 | 22 => return 99_999_999;     --  dates, checked below
         when 17 .. 19 => return 7;                  --  days per stage
         when 20 => return 100;                      --  km per hex
         when 21 => return Ds.Types.Max_Hexes;
         when 23 .. 42 => return 1_000_000_000;      --  kg
         when 44 .. 51 => return 1_000_000;          --  counts
         when 52 => return 10;                       --  hexes per stage
         when 53 => return 66;                       --  d66 threshold
      end case;
   end High_Of;

   function Low_Of (N : Index) return Value is
     (case N is
         when 17 .. 21 => 1,
         when 53 => 11,
         when others => 0);

   procedure Setup
     (G : out Game; P : out Plan; T : Ds.Data.Table; Seed : Unsigned_32;
      Result : out Ds.Data.Status; Failed_Lookup : out Lookup_Index)
   is
      V  : Value_Array := [others => 0];
      Ok : Boolean;
      function Kg (N : Index) return Amount is (Amount (V (N) * 1000));
      function Stock_At (First : Index) return Stock is
        ([Water  => Kg (First),     Fuel   => Kg (First + 1),
          Ammo   => Kg (First + 2), Stores => Kg (First + 3)]);
   begin
      G := (others => <>);
      P := (others => <>);
      Failed_Lookup := 0;
      for N in Index loop
         Ds.Data.Get (T, Key_Of (N), Subject_Of (N), Unit_Of (N), V (N),
                      Result);
         if Result.Code /= Ds.Data.None then
            Failed_Lookup := N;
            return;
         end if;
         Ok := V (N) in Low_Of (N) .. High_Of (N);
         if Ok and then Unit_Of (N) = Ds.Data.Padded_Unit ("yyyymmdd") then
            Ok := Valid_Packed (Natural (V (N)));
         end if;
         if Ok and then N = 53 then
            Ok := V (N) mod 10 in 1 .. 6 and then V (N) / 10 in 1 .. 6;
         end if;
         if Ok and then N = 19 then
            --  the three stages must make up exactly one week
            Ok := V (17) + V (18) + V (19) = 7;
         end if;
         if Ok and then N = 21 then
            Ok := V (N) >= 3;  --  the testbed uses hexes 1 .. 3
         end if;
         if not Ok then
            Result.Code := Ds.Data.Out_Of_Range;
            Failed_Lookup := N;
            return;
         end if;
      end loop;
      Result := Ds.Data.Ok;

      G.R.Water_Man_Day := [Amount (V (1)), Amount (V (2))];
      G.R.Water_Vehicle_Day := [Amount (V (3)), Amount (V (4))];
      G.R.Stores_Man_Day := [Amount (V (5)), Amount (V (6))];
      G.R.Fuel_Soft_Km := Amount (V (7));
      G.R.Fuel_Tank_Km := Amount (V (8));
      G.R.Ammo_Gun_Firing := Amount (V (9));
      G.R.Ammo_Man_Firing := Amount (V (10));
      G.R.Loss_Pct := [Percent (V (11)), Percent (V (12))];
      G.R.Early_Loss_Pct := [Percent (V (13)), Percent (V (14))];
      G.R.Early_From := Unpack (Natural (V (15)));
      G.R.Early_To := Unpack (Natural (V (16)));
      G.R.Stage_Days := [Positive (V (17)), Positive (V (18)),
                         Positive (V (19))];
      G.R.Hex_Km := Positive (V (20));
      G.Hexes := Natural (V (21));
      G.Day := Unpack (Natural (V (22)));
      G.Dice := Ds.Dice.Seeded (Seed);

      Place_Depot (G, Port_Depot, Axis, 1, Stock_At (23));
      Place_Depot (G, Forward_Depot, Axis, 2, Stock_At (27));
      Place_Depot (G, Cw_Depot, Commonwealth, 3, Stock_At (31));
      P.Axis_Arrival := Stock_At (35);
      P.Cw_Arrival := Stock_At (39);
      P.Forward_Share := Percent (V (43));
      Place_Unit (G, Axis_Unit, Axis, 2, Natural (V (44)), Natural (V (45)),
                  Natural (V (46)), Natural (V (47)));
      Place_Unit (G, Cw_Unit, Commonwealth, 3, Natural (V (48)),
                  Natural (V (49)), Natural (V (50)), Natural (V (51)));
      P.Move_Max_Hexes := Natural (V (52));
      P.Fight_From_D66 := Natural (V (53));
   end Setup;

   procedure Run_Week (G : in out Game; P : Plan) is
      Roll : Positive;
      D    : Ds.Dice.D66;
      Hexes_Moved : Natural;
   begin
      Weekly_Losses (G);
      for X in Good loop
         Deliver (G, Port_Depot, X, P.Axis_Arrival (X));
         Deliver (G, Cw_Depot, X, P.Cw_Arrival (X));
         --  Order: send the planned share of what the port holds.
         Transfer (G, Port_Depot, Forward_Depot, X,
                   Percent_Of (G.Depots (Port_Depot).Held (X), P.Forward_Share));
      end loop;
      Issue_Stores (G);
      for S in Stage_No loop
         for U in Unit_Id loop
            if G.Units (U).Used then
               Ds.Dice.Roll (G.Dice, P.Move_Max_Hexes + 1, Roll);
               Hexes_Moved := Roll - 1;
               G.Units (U).Moved := Hexes_Moved > 0;
               Draw (G, U, Fuel,
                     Fuel_Need (G.R, G.Units (U), Hexes_Moved * G.R.Hex_Km));
               Draw (G, U, Water, Water_Need (G.R, G.Units (U), S));
               Ds.Dice.Roll_D66 (G.Dice, D);
               if D >= P.Fight_From_D66 then
                  Draw (G, U, Ammo, Ammo_Need (G.R, G.Units (U)));
               end if;
            end if;
         end loop;
      end loop;
      G.Day := G.Day + Day_Number (Week_Days (G.R));
      G.Week := G.Week + 1;
   end Run_Week;

end Ds.Testbed;
