--  Desert Supply: root package. Plain Ada core, no I/O, no floating point,
--  no tasks, so native and wasm builds compute the same state (D-027).
package Ds with Pure is
   Version_Major : constant := 0;
   Version_Minor : constant := 1;
end Ds;
