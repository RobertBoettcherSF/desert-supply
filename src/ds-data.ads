--  Value tables from data/*.csv (docs/SYSTEM.md 6.1). The core parses text
--  that the caller supplies (a file natively, an embedded copy in wasm), so
--  the core itself does no file I/O. Every value row carries its source:
--
--     key,subject,value,unit,source,source_ref,note
--
--  source is manual | hist | own. source_ref must be "Hb <section>" for
--  manual, "<SOURCES key>:<page or paragraph>" for hist and "B-<n>" (a note
--  in docs/BALANCE.md) for own. Errors come back with line and column; a
--  missing value is an error, never a default.
with Ds.Types; use Ds.Types;

package Ds.Data with Pure is

   Name_Length : constant := 40;
   subtype Name is String (1 .. Name_Length);
   Unit_Length : constant := 12;
   subtype Unit_Name is String (1 .. Unit_Length);

   Max_Rows  : constant := 128;
   Max_Value : constant := 10**15;
   subtype Value_Type is Long_Long_Integer range 0 .. Max_Value;

   type Row is record
      Key     : Name := [others => ' '];
      Subject : Name := [others => ' '];
      Value   : Value_Type := 0;
      Unit    : Unit_Name := [others => ' '];
      Source  : Source_Kind := Own;
      Ref     : Name := [others => ' '];
      File    : Natural := 0;
      Line    : Natural := 0;
   end record;

   type Row_Array is array (1 .. Max_Rows) of Row;

   type Table is record
      Count : Natural := 0;
      Rows  : Row_Array;
   end record;

   type Error_Code is
     (None, Empty_Text, Bad_Header, Wrong_Column_Count, Field_Too_Long,
      Empty_Field, Bad_Number, Bad_Source, Bad_Ref, Too_Many_Rows,
      Duplicate_Row, Missing_Value, Wrong_Unit, Out_Of_Range);

   type Status is record
      Code   : Error_Code := None;
      File   : Natural := 0;
      Line   : Natural := 0;
      Column : Natural := 0;
   end record;

   Ok : constant Status := (others => <>);

   Header : constant String := "key,subject,value,unit,source,source_ref,note";

   --  Appends the rows of one CSV text; File is the caller's number for
   --  that file, so errors and rows can name it.
   procedure Parse
     (Text : String; File : Natural; Into : in out Table;
      Result : out Status);

   --  Looks up (Key, Subject) and checks its unit. On success Result has
   --  Code None and the row's file and line (column 3, the value), so a
   --  caller can report a value it rejects. Missing_Value names file 0 and
   --  line 0, because the row does not exist.
   procedure Get
     (T : Table; Key, Subject, Unit : String; Value : out Value_Type;
      Result : out Status)
     with Pre => Key'Length <= Name_Length
       and then Subject'Length <= Name_Length
       and then Unit'Length <= Unit_Length;

   function Count_Source (T : Table; S : Source_Kind) return Natural;

   function Padded (S : String) return Name
     with Pre => S'Length <= Name_Length;

   function Padded_Unit (S : String) return Unit_Name
     with Pre => S'Length <= Unit_Length;

   function Trimmed (N : String) return String;

end Ds.Data;
