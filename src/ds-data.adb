package body Ds.Data is

   LF : constant Character := Character'Val (10);
   CR : constant Character := Character'Val (13);

   function Padded (S : String) return Name is
      R : Name := [others => ' '];
   begin
      R (1 .. S'Length) := S;
      return R;
   end Padded;

   function Padded_Unit (S : String) return Unit_Name is
      R : Unit_Name := [others => ' '];
   begin
      R (1 .. S'Length) := S;
      return R;
   end Padded_Unit;

   function Trimmed (N : String) return String is
      Last : Natural := N'Last;
   begin
      while Last >= N'First and then N (Last) = ' ' loop
         Last := Last - 1;
      end loop;
      return N (N'First .. Last);
   end Trimmed;

   function Starts_With (S, Prefix : String) return Boolean is
     (S'Length > Prefix'Length
      and then S (S'First .. S'First + Prefix'Length - 1) = Prefix);

   function Ref_Ok (Source : Source_Kind; Ref : String) return Boolean is
   begin
      case Source is
         when Manual => return Starts_With (Ref, "Hb ");
         when Own    => return Starts_With (Ref, "B-");
         when Hist   =>
            for I in Ref'First + 1 .. Ref'Last - 1 loop
               if Ref (I) = ':' then
                  return True;
               end if;
            end loop;
            return False;
      end case;
   end Ref_Ok;

   procedure Parse_Number
     (S : String; Value : out Value_Type; Ok_Number : out Boolean)
   is
      V : Long_Long_Integer := 0;
   begin
      Value := 0;
      Ok_Number := False;
      if S'Length = 0 or else S'Length > 15 then
         return;
      end if;
      for C of S loop
         if C not in '0' .. '9' then
            return;
         end if;
         V := V * 10 + Long_Long_Integer (Character'Pos (C) - 48);
      end loop;
      Value := V;
      Ok_Number := True;
   end Parse_Number;

   procedure Parse
     (Text : String; File : Natural; Into : in out Table;
      Result : out Status)
   is
      Pos       : Natural := Text'First;
      Line_No   : Natural := 0;
      First, Last : Natural;
   begin
      Result := Ok;
      if Text'Length = 0 then
         Result := (Empty_Text, File, 0, 0);
         return;
      end if;
      while Pos <= Text'Last loop
         First := Pos;
         Last := Pos - 1;
         while Last < Text'Last and then Text (Last + 1) /= LF loop
            Last := Last + 1;
         end loop;
         Pos := Last + 2;
         if Last >= First and then Text (Last) = CR then
            Last := Last - 1;
         end if;
         Line_No := Line_No + 1;
         if Line_No = 1 then
            if Text (First .. Last) /= Header then
               Result := (Bad_Header, File, 1, 1);
               return;
            end if;
         elsif Last >= First then
            declare
               Line   : constant String := Text (First .. Last);
               Starts : array (1 .. 8) of Natural := [others => 0];
               Ends   : array (1 .. 8) of Natural := [others => 0];
               Col    : Positive := 1;
               R      : Row;
               Num_Ok : Boolean;
               Src    : Natural := 0;
            begin
               Starts (1) := Line'First;
               for I in Line'Range loop
                  if Line (I) = ',' then
                     Ends (Col) := I - 1;
                     if Col = 7 then
                        Result := (Wrong_Column_Count, File, Line_No, 8);
                        return;
                     end if;
                     Col := Col + 1;
                     Starts (Col) := I + 1;
                  end if;
               end loop;
               Ends (Col) := Line'Last;
               if Col /= 7 then
                  Result := (Wrong_Column_Count, File, Line_No, Col);
                  return;
               end if;
               for C in 1 .. 6 loop
                  if Ends (C) < Starts (C) then
                     Result := (Empty_Field, File, Line_No, C);
                     return;
                  end if;
               end loop;
               for C in 1 .. 6 loop
                  if C /= 3 and then Ends (C) - Starts (C) + 1 >
                    (if C = 4 then Unit_Length else Name_Length)
                  then
                     Result := (Field_Too_Long, File, Line_No, C);
                     return;
                  end if;
               end loop;
               Parse_Number (Line (Starts (3) .. Ends (3)), R.Value, Num_Ok);
               if not Num_Ok then
                  Result := (Bad_Number, File, Line_No, 3);
                  return;
               end if;
               declare
                  S : constant String := Line (Starts (5) .. Ends (5));
               begin
                  if S = "manual" then
                     R.Source := Manual;
                     Src := 1;
                  elsif S = "hist" then
                     R.Source := Hist;
                     Src := 1;
                  elsif S = "own" then
                     R.Source := Own;
                     Src := 1;
                  end if;
               end;
               if Src = 0 then
                  Result := (Bad_Source, File, Line_No, 5);
                  return;
               end if;
               if not Ref_Ok (R.Source, Line (Starts (6) .. Ends (6))) then
                  Result := (Bad_Ref, File, Line_No, 6);
                  return;
               end if;
               R.Key := Padded (Line (Starts (1) .. Ends (1)));
               R.Subject := Padded (Line (Starts (2) .. Ends (2)));
               R.Unit := Padded_Unit (Line (Starts (4) .. Ends (4)));
               R.Ref := Padded (Line (Starts (6) .. Ends (6)));
               R.File := File;
               R.Line := Line_No;
               for I in 1 .. Into.Count loop
                  if Into.Rows (I).Key = R.Key
                    and then Into.Rows (I).Subject = R.Subject
                  then
                     Result := (Duplicate_Row, File, Line_No, 1);
                     return;
                  end if;
               end loop;
               if Into.Count = Max_Rows then
                  Result := (Too_Many_Rows, File, Line_No, 1);
                  return;
               end if;
               Into.Count := Into.Count + 1;
               Into.Rows (Into.Count) := R;
            end;
         end if;
      end loop;
   end Parse;

   procedure Get
     (T : Table; Key, Subject, Unit : String; Value : out Value_Type;
      Result : out Status)
   is
      K : constant Name := Padded (Key);
      S : constant Name := Padded (Subject);
   begin
      Value := 0;
      for I in 1 .. T.Count loop
         if T.Rows (I).Key = K and then T.Rows (I).Subject = S then
            if T.Rows (I).Unit /= Padded_Unit (Unit) then
               Result := (Wrong_Unit, T.Rows (I).File, T.Rows (I).Line, 4);
            else
               Value := T.Rows (I).Value;
               Result := (None, T.Rows (I).File, T.Rows (I).Line, 3);
            end if;
            return;
         end if;
      end loop;
      Result := (Missing_Value, 0, 0, 0);
   end Get;

   function Count_Source (T : Table; S : Source_Kind) return Natural is
      N : Natural := 0;
   begin
      for I in 1 .. T.Count loop
         if T.Rows (I).Source = S then
            N := N + 1;
         end if;
      end loop;
      return N;
   end Count_Source;

end Ds.Data;
