with Ds.Data;
with Ds.Embedded;
with Ds.State;
with Ds.Testbed;
with Ds.Calendar;

package body Ds.Api is

   use type Ds.Data.Error_Code;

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

end Ds.Api;
