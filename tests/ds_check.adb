--  Native checks with contracts on (-gnata). One summary line per mode;
--  any failure prints file:line context and exits with status 1.
--    unit | data | invariants | determinism | hash
with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_IO; use Ada.Text_IO;
with Ada.Streams.Stream_IO;
with Interfaces; use Interfaces;
with Ds.Types; use Ds.Types;
with Ds.Dice;
with Ds.Calendar; use Ds.Calendar;
with Ds.Data; use Ds.Data;
with Ds.Embedded;
with Ds.State; use Ds.State;
with Ds.Supply; use Ds.Supply;
with Ds.Testbed;
with Ds.Api;

procedure Ds_Check is

   Failures : Natural := 0;

   procedure Check (Cond : Boolean; What : String) is
   begin
      if not Cond then
         Failures := Failures + 1;
         Put_Line (Standard_Error, "FAIL: " & What);
      end if;
   end Check;

   function Img (V : Long_Long_Integer) return String is
      S : constant String := Long_Long_Integer'Image (V);
   begin
      return (if V < 0 then S else S (S'First + 1 .. S'Last));
   end Img;

   function Sp (V : Long_Long_Integer) return String is (" " & Img (V));
   function Sp (V : Integer) return String is (Sp (Long_Long_Integer (V)));

   function Hex (V : Unsigned_64) return String is
      Digits_16 : constant String := "0123456789abcdef";
      R : String (1 .. 16);
      W : Unsigned_64 := V;
   begin
      for I in reverse R'Range loop
         R (I) := Digits_16 (Integer (W and 15) + 1);
         W := Shift_Right (W, 4);
      end loop;
      return R;
   end Hex;

   function Read_File (Path : String) return String is
      package SIO renames Ada.Streams.Stream_IO;
      F : SIO.File_Type;
   begin
      SIO.Open (F, SIO.In_File, Path);
      declare
         N : constant Natural := Natural (SIO.Size (F));
         S : String (1 .. N);
      begin
         String'Read (SIO.Stream (F), S);
         SIO.Close (F);
         return S;
      end;
   end Read_File;

   function File_Name (N : Natural) return String is
     (case N is
         when Ds.Embedded.Consumption_File => "data/consumption.csv",
         when Ds.Embedded.Scenario_Test_File => "data/scenario_test.csv",
         when others => "file" & N'Image);

   function Where (S : Status) return String is
     (File_Name (S.File)
      & ":" & Img (Long_Long_Integer (S.Line))
      & ":" & Img (Long_Long_Integer (S.Column))
      & ": " & S.Code'Image);

   procedure Load (T : out Table; S : out Status) is
   begin
      T := (others => <>);
      Parse (Ds.Embedded.Consumption, Ds.Embedded.Consumption_File, T, S);
      if S.Code = None then
         Parse (Ds.Embedded.Scenario_Test, Ds.Embedded.Scenario_Test_File,
                T, S);
      end if;
   end Load;

   procedure New_Game
     (G : out Game; P : out Ds.Testbed.Plan; Seed : Unsigned_32)
   is
      T      : Table;
      S      : Status;
      Failed : Ds.Testbed.Lookup_Index;
   begin
      Load (T, S);
      Check (S.Code = None, "load: " & Where (S));
      Ds.Testbed.Setup (G, P, T, Seed, S, Failed);
      Check (S.Code = None, "setup: " & Where (S) & " lookup "
             & Ds.Testbed.Lookup_Name (Failed));
   end New_Game;

   --------------------------------------------------------------------
   procedure Unit_Mode is
      St    : Ds.Dice.Stream := Ds.Dice.Seeded (42);
      Faces : array (1 .. 6) of Natural := [others => 0];
      R     : Positive;
      Sum   : Ds.Dice.Sum_2d6;
      D     : Ds.Dice.D66;
      Pc    : Ds.Dice.Percent_Roll;
      Seen_2, Seen_12, Seen_11, Seen_66, Seen_1, Seen_100 : Boolean :=
        False;
      Y : Year_Number;
      M : Month_Number;
      Dm : Day_Of_Month;
      G : Game;
      P : Ds.Testbed.Plan;
      U : Unit_Rec;
      Cases : Natural := 0;
   begin
      for I in 1 .. 60_000 loop
         Ds.Dice.Roll (St, 6, R);
         Faces (R) := Faces (R) + 1;
      end loop;
      for F of Faces loop
         Check (F in 9_000 .. 11_000, "d6 face count" & F'Image);
      end loop;
      for I in 1 .. 20_000 loop
         Ds.Dice.Roll_2d6_Sum (St, Sum);
         Seen_2 := Seen_2 or else Sum = 2;
         Seen_12 := Seen_12 or else Sum = 12;
         Ds.Dice.Roll_D66 (St, D);
         Seen_11 := Seen_11 or else D = 11;
         Seen_66 := Seen_66 or else D = 66;
         Ds.Dice.Roll_Percent (St, Pc);
         Seen_1 := Seen_1 or else Pc = 1;
         Seen_100 := Seen_100 or else Pc = 100;
      end loop;
      Check (Seen_2 and Seen_12 and Seen_11 and Seen_66 and Seen_1
             and Seen_100, "dice reach their ends");
      Check (Ds.Dice.Draws (St) = 60_000 + 20_000 * 5, "dice draw count");
      Cases := Cases + 4;

      Check (From_Date (1940, 1, 1) = 0, "day 0");
      Check (From_Date (1941, 1, 1) = 366, "1940 is a leap year");
      Check (Packed (Unpack (19410406)) = 19410406, "date round trip");
      Check (not Valid_Packed (19410230), "30 Feb rejected");
      Check (Valid_Packed (19400229), "29 Feb 1940 accepted");
      for N in Day_Number range 0 .. 3_000 loop
         To_Date (N, Y, M, Dm);
         Check (From_Date (Y, M, Dm) = N, "calendar" & N'Image);
      end loop;
      Cases := Cases + 6;

      Check (Percent_Of (999, 6) = 59, "6% of 999 rounds down to 59");
      Check (Percent_Of (100, 9) = 9, "9% of 100");
      Check (Percent_Of (0, 100) = 0, "0 stays 0");
      Cases := Cases + 3;

      New_Game (G, P, 1);
      --  Hand-computed from data/: 2273 g water per man per day,
      --  4546 g per vehicle per day, stage 3 has 3 days.
      U := (Used => True, Owner => Axis, Hex => 2, Men => 100, Soft => 10,
            Tanks => 5, Guns => 4, Moved => False, Short => No_Stock);
      Check (Water_Need (G.R, U, 3) = 100 * 2273 * 3, "water, not moved");
      U.Moved := True;
      Check (Water_Need (G.R, U, 1) = (100 * 2273 + 15 * 4546) * 2,
             "water, moved");
      Check (Fuel_Need (G.R, U, 16) = (10 * 172 + 5 * 573) * 16, "fuel");
      Check (Stores_Need (G.R, U) = 100 * 1324 * 7, "stores per week");
      Check (Ammo_Need (G.R, U) = 4 * 600_000 + 100 * 2000, "ammo");
      Check (Week_Days (G.R) = 7, "week days");
      Cases := Cases + 6;

      --  Loss rates (data/consumption.csv B-007..B-009): Commonwealth 8%
      --  while flimsy tins are in use (to 1942-12-31), then 3%; Axis 3%.
      G.Day := Unpack (19410825);
      Check (Loss_Percent (G, Commonwealth) = 8, "early CW loss");
      Check (Loss_Percent (G, Axis) = 3, "Axis loss");
      G.Day := Unpack (19421231);
      Check (Loss_Percent (G, Commonwealth) = 8, "last flimsy day");
      G.Day := Unpack (19430101);
      Check (Loss_Percent (G, Commonwealth) = 3, "late CW loss");
      Cases := Cases + 4;

      --  Draw: shortage is recorded, not hidden.
      New_Game (G, P, 1);
      declare
         Before : constant Amount := G.Depots (Ds.Testbed.Cw_Depot).Held
           (Water);
      begin
         Draw (G, Ds.Testbed.Cw_Unit, Water, Before + 5);
         Check (G.Depots (Ds.Testbed.Cw_Depot).Held (Water) = 0,
                "draw empties the depot");
         Check (G.Units (Ds.Testbed.Cw_Unit).Short (Water) = 5,
                "draw records the shortfall");
         Check (Balanced (G), "balanced after draw");
         Transfer (G, Ds.Testbed.Port_Depot, Ds.Testbed.Forward_Depot, Fuel,
                   1000);
         Check (Balanced (G), "balanced after transfer");
         Deliver (G, Ds.Testbed.Port_Depot, Ammo, 777);
         Check (G.Book (Axis).Inflow (Ammo) = 777, "delivery is inflow");
         Check (Balanced (G), "balanced after delivery");
      end;
      Cases := Cases + 6;
      Put_Line ("unit ok: " & Img (Long_Long_Integer (Cases))
                & " checks (dice, calendar, rounding, consumption, losses,"
                & " draw/transfer/deliver)");
   end Unit_Mode;

   --------------------------------------------------------------------
   Error_Cases : Natural := 0;

   procedure Expect_Error
     (Text : String; Code : Error_Code; Line, Column : Natural)
   is
      T : Table;
      S : Status;
   begin
      Error_Cases := Error_Cases + 1;
      Parse (Text, 9, T, S);
      Check (S.Code = Code and then S.Line = Line and then S.Column = Column,
             "expected " & Code'Image & " at" & Line'Image & Column'Image
             & ", got " & Where (S));
   end Expect_Error;

   function Contains (Hay, Needle : String) return Boolean is
   begin
      for I in Hay'First .. Hay'Last - Needle'Length + 1 loop
         if Hay (I .. I + Needle'Length - 1) = Needle then
            return True;
         end if;
      end loop;
      return False;
   end Contains;

   procedure Data_Mode is
      LF  : constant Character := Character'Val (10);
      H   : constant String := Header & LF;
      T   : Table;
      S   : Status;
      V   : Value_Type;
      Sources : constant String := Read_File ("SOURCES.md");
      Balance : constant String := Read_File ("docs/BALANCE.md");
   begin
      Check (Read_File ("data/consumption.csv") = Ds.Embedded.Consumption,
             "embedded consumption.csv is stale (run tools/gen_data.py)");
      Check (Read_File ("data/scenario_test.csv")
             = Ds.Embedded.Scenario_Test,
             "embedded scenario_test.csv is stale (run tools/gen_data.py)");
      Load (T, S);
      Check (S.Code = None, "data loads: " & Where (S));
      for I in 1 .. T.Count loop
         declare
            Ref : constant String := Trimmed (T.Rows (I).Ref);
            Key_End : Natural := Ref'First;
            At_Row : constant String :=
              File_Name (T.Rows (I).File) & ":"
              & Img (Long_Long_Integer (T.Rows (I).Line)) & ":6";
         begin
            case T.Rows (I).Source is
               when Hist =>
                  while Ref (Key_End) /= ':' loop
                     Key_End := Key_End + 1;
                  end loop;
                  Check (Contains (Sources, "`" & Ref (Ref'First .. Key_End - 1)
                                   & "`"),
                         At_Row & ": source key not in SOURCES.md: " & Ref);
               when Own =>
                  Check (Contains (Balance, "## " & Ref & " "),
                         At_Row & ": note not in docs/BALANCE.md: " & Ref);
            end case;
         end;
      end loop;

      Expect_Error ("", Empty_Text, 0, 0);
      Expect_Error ("key,subject" & LF, Bad_Header, 1, 1);
      Expect_Error (H & "a,b,1,g,hist,X:1" & LF, Wrong_Column_Count, 2, 6);
      Expect_Error (H & "a,b,1,g,hist,X:1,n,extra" & LF,
                    Wrong_Column_Count, 2, 8);
      Expect_Error (H & "a,,1,g,hist,X:1," & LF, Empty_Field, 2, 2);
      Expect_Error (H & "a,b,1x,g,hist,X:1," & LF, Bad_Number, 2, 3);
      Expect_Error (H & "a,b,-1,g,hist,X:1," & LF, Bad_Number, 2, 3);
      Expect_Error (H & "a,b,1,g,guess,X:1," & LF, Bad_Source, 2, 5);
      Expect_Error (H & "a,b,1,g,hist,X1," & LF, Bad_Ref, 2, 6);
      --  Only hist and own exist; any other source is refused, manual too.
      Expect_Error (H & "a,b,1,g,manual,X 1," & LF, Bad_Source, 2, 5);
      Expect_Error (H & "a,b,1,g,own,note," & LF, Bad_Ref, 2, 6);
      Expect_Error (H & "a,b,1,g,own,B-1," & LF & "a,b,2,g,own,B-1," & LF,
                    Duplicate_Row, 3, 1);
      Expect_Error (H & "a,b,1,grams_per_unit,own,B-1," & LF,
                    Field_Too_Long, 2, 4);

      Get (T, "water_man_day", "axis", "kg", V, S);
      Check (S.Code = Wrong_Unit and then S.File = 1 and then S.Line = 2,
             "unit mismatch reported at its row: " & Where (S));
      Get (T, "no_such_key", "axis", "g", V, S);
      Check (S.Code = Missing_Value, "missing value reported");
      Error_Cases := Error_Cases + 2;

      declare
         Bad : Table;
         G   : Game;
         P   : Ds.Testbed.Plan;
         Failed : Ds.Testbed.Lookup_Index;
      begin
         Parse (H & "water_man_day,axis,2273,g,own,B-1," & LF, 1, Bad, S);
         Ds.Testbed.Setup (G, P, Bad, 1, S, Failed);
         Check (S.Code = Missing_Value and then Failed = 2,
                "setup names the first missing value: "
                & Ds.Testbed.Lookup_Name (Failed));
         Bad := T;
         for I in 1 .. Bad.Count loop
            if Trimmed (Bad.Rows (I).Key) = "stage_days"
              and then Trimmed (Bad.Rows (I).Subject) = "stage_3"
            then
               Bad.Rows (I).Value := 4;
            end if;
         end loop;
         Ds.Testbed.Setup (G, P, Bad, 1, S, Failed);
         Check (S.Code = Out_Of_Range and then Failed = 19,
                "stages must add up to 7 days: " & Where (S));
         Error_Cases := Error_Cases + 2;
      end;

      Put_Line ("data ok: " & Img (Long_Long_Integer (T.Count)) & " values ("
                & Img (Long_Long_Integer (Count_Source (T, Hist))) & " hist, "
                & Img (Long_Long_Integer (Count_Source (T, Own))) & " own),"
                & " " & Img (Long_Long_Integer (Error_Cases))
                & " error cases with file, line and column");
   end Data_Mode;

   --------------------------------------------------------------------
   procedure Invariants_Mode is
      G : Game;
      P : Ds.Testbed.Plan;
      Weeks : Natural := 0;
      Short_Seen : Boolean := False;
      Lost_Seen  : Boolean := False;
   begin
      for Seed in Unsigned_32 range 1 .. 20 loop
         New_Game (G, P, Seed);
         for W in 1 .. 52 loop
            Ds.Testbed.Run_Week (G, P);
            Check (Balanced (G), "balance seed" & Seed'Image & " week"
                   & W'Image);
            Weeks := Weeks + 1;
         end loop;
         for U of G.Units loop
            if U.Used and then U.Short (Water) > 0 then
               Short_Seen := True;
            end if;
         end loop;
         Lost_Seen := Lost_Seen or else G.Book (Commonwealth).Lost (Fuel) > 0;
      end loop;
      Check (Short_Seen, "the test scenario runs short of water somewhere");
      Check (Lost_Seen, "fuel is lost to evaporation");
      Put_Line ("invariants ok: " & Img (Long_Long_Integer (Weeks))
                & " weeks (20 seeds x 52), every good balanced every week");
   end Invariants_Mode;

   procedure Determinism_Mode is
      A, B, C : Game;
      P : Ds.Testbed.Plan;
   begin
      New_Game (A, P, 7);
      New_Game (B, P, 7);
      New_Game (C, P, 8);
      Check (Hash (A) = Hash (B), "same seed, same start hash");
      for W in 1 .. 26 loop
         Ds.Testbed.Run_Week (A, P);
         Ds.Testbed.Run_Week (B, P);
         Ds.Testbed.Run_Week (C, P);
         Check (Hash (A) = Hash (B), "same seed, same hash week" & W'Image);
      end loop;
      Check (Hash (A) /= Hash (C), "another seed, another history");
      Put_Line ("determinism ok: 26 weeks, same seed same hash, other seed"
                & " differs");
   end Determinism_Mode;

   --  Through the host interface, exactly as tools/wasm_check.mjs does.
   procedure Hash_Mode is
      Seeds : constant array (1 .. 5) of Unsigned_32 :=
        [1, 7919, 2147483647, 4294967295, 0];
      Rc : Integer;
   begin
      for Seed of Seeds loop
         Rc := Ds.Api.Setup (Seed);
         if Rc /= 0 then
            Put_Line ("E " & Seed'Image & Rc'Image);
            Failures := Failures + 1;
         else
            for W in 0 .. 12 loop
               if W > 0 then
                  Rc := Ds.Api.Week;
                  Check (Rc = 0, "week");
               end if;
               Put_Line ("W" & Seed'Image & Ds.Api.Weeks_Done'Image
                         & Ds.Api.Date'Image & " "
                         & Hex (Shift_Left (Unsigned_64 (Ds.Api.Hash_Hi), 32)
                                or Unsigned_64 (Ds.Api.Hash_Lo))
                         & Ds.Api.Balanced'Image);
            end loop;
            --  State read-out after week 12, as the page shows it.
            for D in 1 .. 4 loop
               Put_Line ("D" & Sp (Long_Long_Integer (Seed)) & Sp (Long_Long_Integer (D))
                         & Sp (Ds.Api.Depot_Used (D))
                         & Sp (Ds.Api.Depot_Owner (D))
                         & Sp (Ds.Api.Depot_Hex (D))
                         & Sp (Ds.Api.Depot_Kg (D, 0))
                         & Sp (Ds.Api.Depot_Kg (D, 1))
                         & Sp (Ds.Api.Depot_Kg (D, 2))
                         & Sp (Ds.Api.Depot_Kg (D, 3)));
            end loop;
            for U in 1 .. 3 loop
               Put_Line ("U" & Sp (Long_Long_Integer (Seed)) & Sp (Long_Long_Integer (U))
                         & Sp (Ds.Api.Unit_Used (U))
                         & Sp (Ds.Api.Unit_Owner (U))
                         & Sp (Ds.Api.Unit_Hex (U))
                         & Sp (Ds.Api.Unit_Short_Kg (U, 0))
                         & Sp (Ds.Api.Unit_Short_Kg (U, 1))
                         & Sp (Ds.Api.Unit_Short_Kg (U, 2))
                         & Sp (Ds.Api.Unit_Short_Kg (U, 3)));
            end loop;
            for S in 0 .. 2 loop
               Put_Line ("L" & Sp (Long_Long_Integer (Seed)) & Sp (Long_Long_Integer (S))
                         & Sp (Ds.Api.Consumed_Kg (S, 0))
                         & Sp (Ds.Api.Consumed_Kg (S, 1))
                         & Sp (Ds.Api.Consumed_Kg (S, 2))
                         & Sp (Ds.Api.Consumed_Kg (S, 3))
                         & Sp (Ds.Api.Lost_Kg (S, 0))
                         & Sp (Ds.Api.Lost_Kg (S, 1))
                         & Sp (Ds.Api.Lost_Kg (S, 2))
                         & Sp (Ds.Api.Lost_Kg (S, 3)));
            end loop;
            Put_Line ("X" & Sp (Long_Long_Integer (Seed)) & Sp (Ds.Api.Depot_Kg (1, 4))
                      & Sp (Ds.Api.Unit_Short_Kg (1, -1)));
         end if;
      end loop;
   end Hash_Mode;

begin
   if Argument_Count /= 1 then
      Put_Line (Standard_Error, "usage: ds_check unit|data|invariants|"
                & "determinism|hash");
      Set_Exit_Status (2);
      return;
   end if;
   declare
      Mode : constant String := Argument (1);
   begin
      if Mode = "unit" then
         Unit_Mode;
      elsif Mode = "data" then
         Data_Mode;
      elsif Mode = "invariants" then
         Invariants_Mode;
      elsif Mode = "determinism" then
         Determinism_Mode;
      elsif Mode = "hash" then
         Hash_Mode;
      else
         Put_Line (Standard_Error, "unknown mode " & Mode);
         Set_Exit_Status (2);
         return;
      end if;
   end;
   if Failures > 0 then
      Put_Line (Standard_Error, Img (Long_Long_Integer (Failures))
                & " failures");
      Set_Exit_Status (1);
   end if;
end Ds_Check;
