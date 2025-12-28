let () =
  if Array.length Sys.argv <> 2 then begin
    Printf.eprintf "Usage: %s fichier_test.txt\n" Sys.argv.(0);
    exit 1
  end;
  Phase3.solve_phase3 Sys.argv.(1)
