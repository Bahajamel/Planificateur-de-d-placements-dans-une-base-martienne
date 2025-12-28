let () =
  if Array.length Sys.argv <> 2 then (
    Printf.eprintf "Usage: %s <fichier_test>\n" Sys.argv.(0);
    exit 1
  );
  Phase2.solve_phase2 Sys.argv.(1)
