let () =
  if Array.length Sys.argv <> 2 then (
    Printf.eprintf "Usage: %s <fichier_test>\n" Sys.argv.(0);
    exit 1
  );
  Phase1.solve_phase1 Sys.argv.(1)
