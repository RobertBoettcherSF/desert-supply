--  Calendar days as integers: day 0 is 1940-01-01 (proleptic Gregorian).
package Ds.Calendar with Pure is

   type Day_Number is range 0 .. 80_000;  --  up to the year 2159

   subtype Year_Number is Integer range 1940 .. 2199;
   subtype Month_Number is Integer range 1 .. 12;
   subtype Day_Of_Month is Integer range 1 .. 31;

   function Days_In_Month (Y : Year_Number; M : Month_Number)
     return Day_Of_Month;

   function Valid (Y : Year_Number; M : Month_Number; D : Day_Of_Month)
     return Boolean is (D <= Days_In_Month (Y, M));

   function From_Date (Y : Year_Number; M : Month_Number; D : Day_Of_Month)
     return Day_Number
     with Pre => Valid (Y, M, D);

   procedure To_Date
     (N : Day_Number; Y : out Year_Number; M : out Month_Number;
      D : out Day_Of_Month);

   --  YYYYMMDD as one integer, e.g. 19410406.
   function Packed (N : Day_Number) return Natural;

   function Valid_Packed (P : Natural) return Boolean;

   function Unpack (P : Natural) return Day_Number
     with Pre => Valid_Packed (P);

end Ds.Calendar;
