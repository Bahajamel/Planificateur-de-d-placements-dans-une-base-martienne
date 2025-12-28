(* ========================================================================= *)
(* PHASE 3 : Planification autonome complète                                *)
(* Réutilisation des modules Phase1 et Phase2                               *)
(* ========================================================================= *)

(**
   Calcule automatiquement les chemins optimaux pour chaque personne.
   
   @requires graph graphe construit avec Phase1, pairs liste de (départ, arrivée)
   @ensures retourne la liste des chemins calculés (un par personne)
   @raises Failure si un chemin n'existe pas entre un couple (départ, arrivée)
*)
let compute_paths graph pairs =
  List.map
    (fun (start, goal) ->
       let start = String.trim start in
       let goal  = String.trim goal in
       let (_, path) = Phase1.dijkstra graph start goal in
       path)
    pairs

(**
   Résout le problème de la Phase 3 : lit le fichier, calcule les chemins optimaux,
   les ordonnance et affiche le résultat.
   
   @requires filename est un chemin vers un fichier valide au format Phase 3
   @ensures affiche les chemins ordonnancés avec timestamps et le makespan sur stdout
   @raises Sys_error si le fichier n'existe pas
   @raises Scanf.Scan_failure si le format du fichier est invalide
   @raises Failure si un chemin n'existe pas ou un tunnel est inexistant
*)
let solve_phase3 filename =
  try
    (* 1. Lecture du fichier *)
    let (transitions, pairs) = Analyse.analyse_file_3 filename in
    
    (* 2. Construction du graphe pour Dijkstra (Phase 1) *)
    let graph = Phase1.build_graph transitions in
    
    (* 3. Calcul des chemins optimaux pour chaque personne *)
    let trajets = compute_paths graph pairs in
    
    (* 4. Construction de la duration_map pour l'ordonnancement (Phase 2) *)
    let duration_map = Phase2.build_duration_map transitions in
    
    (* 5. Ordonnancement des chemins avec l'algorithme parallèle optimisé *)
    let (solutions, makespan) = Phase2.schedule_all_paths_parallel duration_map trajets in
    
    (* 6. Affichage des résultats *)
    Analyse.output_sol_2 solutions;
    Printf.printf "%d\n" makespan
    
  with
  | Sys_error msg ->
      Printf.eprintf "Erreur fichier: %s\n" msg;
      exit 1
  | Scanf.Scan_failure msg ->
      Printf.eprintf "Erreur format: %s\n" msg;
      exit 1
  | Failure msg ->
      Printf.eprintf "Erreur: %s\n" msg;
      exit 1