--  Integer host interface (wasm exports). Native builds compile and call
--  it too, so the smoke covers it with contracts on (D-027).
with Interfaces; use Interfaces;

package Ds.Api is

   --  Loads the embedded data and sets up the test scenario.
   --  Returns 0, or 1000 * error code + lookup number (see Ds.Data and
   --  Ds.Testbed.Lookup_Name); the error line is in ds_error_line.
   function Setup (Seed : Unsigned_32) return Integer
     with Export, Convention => C, External_Name => "ds_setup";

   function Error_File return Integer
     with Export, Convention => C, External_Name => "ds_error_file";
   function Error_Line return Integer
     with Export, Convention => C, External_Name => "ds_error_line";
   function Error_Column return Integer
     with Export, Convention => C, External_Name => "ds_error_column";

   --  Runs one week: 0, or -1 when Setup has not succeeded.
   function Week return Integer
     with Export, Convention => C, External_Name => "ds_week";

   function Weeks_Done return Integer
     with Export, Convention => C, External_Name => "ds_weeks_done";

   function Balanced return Integer
     with Export, Convention => C, External_Name => "ds_balanced";

   function Hash_Hi return Unsigned_32
     with Export, Convention => C, External_Name => "ds_hash_hi";
   function Hash_Lo return Unsigned_32
     with Export, Convention => C, External_Name => "ds_hash_lo";

   --  Calendar date of the current week start as YYYYMMDD.
   function Date return Integer
     with Export, Convention => C, External_Name => "ds_date";

   --  State read-out for the page. Goods are numbered 0 Water, 1 Fuel,
   --  2 Ammo, 3 Stores; sides 0 Axis, 1 Commonwealth. Amounts come back in
   --  whole kilograms (grams / 1000, rounded down). A bad index gives -1, and
   --  an amount that does not fit a 32-bit integer gives -2; nothing is
   --  clamped.
   function Depot_Used (D : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_depot_used";
   function Depot_Owner (D : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_depot_owner";
   function Depot_Hex (D : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_depot_hex";
   function Depot_Kg (D, Good : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_depot_kg";
   function Unit_Used (U : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_unit_used";
   function Unit_Owner (U : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_unit_owner";
   function Unit_Hex (U : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_unit_hex";
   function Unit_Short_Kg (U, Good : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_unit_short_kg";
   function Consumed_Kg (Side, Good : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_consumed_kg";
   function Lost_Kg (Side, Good : Integer) return Integer
     with Export, Convention => C, External_Name => "ds_lost_kg";

end Ds.Api;
