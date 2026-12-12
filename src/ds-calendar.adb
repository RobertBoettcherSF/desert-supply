package body Ds.Calendar is

   function Leap (Y : Year_Number) return Boolean is
     ((Y mod 4 = 0 and then Y mod 100 /= 0) or else Y mod 400 = 0);

   function Days_In_Month (Y : Year_Number; M : Month_Number)
     return Day_Of_Month is
   begin
      case M is
         when 2 => return (if Leap (Y) then 29 else 28);
         when 4 | 6 | 9 | 11 => return 30;
         when others => return 31;
      end case;
   end Days_In_Month;

   function Days_In_Year (Y : Year_Number) return Natural is
     (if Leap (Y) then 366 else 365);

   function From_Date (Y : Year_Number; M : Month_Number; D : Day_Of_Month)
     return Day_Number
   is
      N : Natural := 0;
   begin
      for Year in Year_Number'First .. Y - 1 loop
         N := N + Days_In_Year (Year);
      end loop;
      for Month in 1 .. M - 1 loop
         N := N + Days_In_Month (Y, Month);
      end loop;
      return Day_Number (N + D - 1);
   end From_Date;

   procedure To_Date
     (N : Day_Number; Y : out Year_Number; M : out Month_Number;
      D : out Day_Of_Month)
   is
      Left : Natural := Natural (N);
   begin
      Y := Year_Number'First;
      while Left >= Days_In_Year (Y) loop
         Left := Left - Days_In_Year (Y);
         Y := Y + 1;
      end loop;
      M := 1;
      while Left >= Days_In_Month (Y, M) loop
         Left := Left - Days_In_Month (Y, M);
         M := M + 1;
      end loop;
      D := Left + 1;
   end To_Date;

   function Packed (N : Day_Number) return Natural is
      Y : Year_Number;
      M : Month_Number;
      D : Day_Of_Month;
   begin
      To_Date (N, Y, M, D);
      return Y * 10_000 + M * 100 + D;
   end Packed;

   function Valid_Packed (P : Natural) return Boolean is
      Y : constant Natural := P / 10_000;
      M : constant Natural := (P / 100) mod 100;
      D : constant Natural := P mod 100;
   begin
      return Y in Year_Number and then M in Month_Number
        and then D in Day_Of_Month
        and then D <= Days_In_Month (Y, M);
   end Valid_Packed;

   function Unpack (P : Natural) return Day_Number is
     (From_Date (P / 10_000, (P / 100) mod 100, P mod 100));

end Ds.Calendar;
