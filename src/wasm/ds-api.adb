with Ds.Data;
with Ds.Embedded;
with Ds.State;
with Ds.Testbed;
with Ds.Calendar;
with Ds.Types;

package body Ds.Api is

   use type Ds.Data.Error_Code;
   use type Ds.Types.Amount;

   G     : Ds.State.Game;
   P     : Ds.Testbed.Plan;
   T     : Ds.Data.Table;
   Last  : Ds.Data.Status;
   Ready : Boolean := False;

   function Setup (Seed : Unsigned_32) return Integer is
      Failed : Ds.Testbed.Lookup_Index := 0;
   begin
      Ready := False;
      T := (others => <>);
      Ds.Data.Parse (Ds.Embedded.Consumption, Ds.Embedded.Consumption_File,
                     T, Last);
      if Last.Code = Ds.Data.None then
         Ds.Data.Parse (Ds.Embedded.Scenario_Test,
                        Ds.Embedded.Scenario_Test_File, T, Last);
      end if;
      if Last.Code = Ds.Data.None then
         Ds.Testbed.Setup (G, P, T, Seed, Last, Failed);
      end if;
      if Last.Code /= Ds.Data.None then
         return 1000 * Ds.Data.Error_Code'Pos (Last.Code) + Failed;
      end if;
      Ready := True;
      return 0;
   end Setup;

   function Error_File return Integer is (Last.File);
   function Error_Line return Integer is (Last.Line);
   function Error_Column return Integer is (Last.Column);

   function Week return Integer is
   begin
      if not Ready then
         return -1;
      end if;
      Ds.Testbed.Run_Week (G, P);
      return 0;
   end Week;

   function Weeks_Done return Integer is (G.Week);

   function Balanced return Integer is
     (if Ds.State.Balanced (G) then 1 else 0);

   function Hash_Hi return Unsigned_32 is
     (Unsigned_32 (Shift_Right (Ds.State.Hash (G), 32)));
   function Hash_Lo return Unsigned_32 is
     (Unsigned_32 (Ds.State.Hash (G) and 16#FFFF_FFFF#));

   function Date return Integer is (Ds.Calendar.Packed (G.Day));

   function Kg (A : Ds.Types.Amount) return Integer is
      K : constant Ds.Types.Amount := A / 1000;
   begin
      if K > Ds.Types.Amount (Integer'Last) then
         return -2;
      end if;
      return Integer (K);
   end Kg;

   function Depot_Ok (D : Integer) return Boolean is
     (D in 1 .. Integer (Ds.Types.Depot_Id'Last)
      and then G.Depots (Ds.Types.Depot_Id (D)).Used);

   function Unit_Ok (U : Integer) return Boolean is
     (U in 1 .. Integer (Ds.Types.Unit_Id'Last)
      and then G.Units (Ds.Types.Unit_Id (U)).Used);

   function Good_Ok (X : Integer) return Boolean is
     (X in 0 .. Ds.Types.Good'Pos (Ds.Types.Good'Last));

   function Side_Ok (S : Integer) return Boolean is
     (S in 0 .. Ds.Types.Side'Pos (Ds.Types.Side'Last));

   function Depot_Used (D : Integer) return Integer is
     (if Depot_Ok (D) then 1 else 0);

   function Depot_Owner (D : Integer) return Integer is
     (if Depot_Ok (D)
      then Ds.Types.Side'Pos (G.Depots (Ds.Types.Depot_Id (D)).Owner)
      else -1);

   function Depot_Hex (D : Integer) return Integer is
     (if Depot_Ok (D) then Integer (G.Depots (Ds.Types.Depot_Id (D)).Hex)
      else -1);

   function Depot_Kg (D, Good : Integer) return Integer is
     (if Depot_Ok (D) and then Good_Ok (Good)
      then Kg (G.Depots (Ds.Types.Depot_Id (D)).Held
                 (Ds.Types.Good'Val (Good)))
      else -1);

   function Unit_Used (U : Integer) return Integer is
     (if Unit_Ok (U) then 1 else 0);

   function Unit_Owner (U : Integer) return Integer is
     (if Unit_Ok (U)
      then Ds.Types.Side'Pos (G.Units (Ds.Types.Unit_Id (U)).Owner)
      else -1);

   function Unit_Hex (U : Integer) return Integer is
     (if Unit_Ok (U) then Integer (G.Units (Ds.Types.Unit_Id (U)).Hex)
      else -1);

   function Unit_Short_Kg (U, Good : Integer) return Integer is
     (if Unit_Ok (U) and then Good_Ok (Good)
      then Kg (G.Units (Ds.Types.Unit_Id (U)).Short
                 (Ds.Types.Good'Val (Good)))
      else -1);

   function Consumed_Kg (Side, Good : Integer) return Integer is
     (if Side_Ok (Side) and then Good_Ok (Good)
      then Kg (G.Book (Ds.Types.Side'Val (Side)).Consumed
                 (Ds.Types.Good'Val (Good)))
      else -1);

   function Lost_Kg (Side, Good : Integer) return Integer is
     (if Side_Ok (Side) and then Good_Ok (Good)
      then Kg (G.Book (Ds.Types.Side'Val (Side)).Lost
                 (Ds.Types.Good'Val (Good)))
      else -1);

end Ds.Api;
