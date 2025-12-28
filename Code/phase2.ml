(* ========================================================================= *)
(* PHASE 2 : Ordonnancement optimal de déplacements multiples              *)
(* Version CORRIGÉE avec ordonnancement PARALLÈLE                          *)
(* ========================================================================= *)

module Tunnel = struct
  type t = string * string
  
  let make a b =
    let clean s = String.trim s in
    let a = clean a in
    let b = clean b in
    if a <= b then (a, b) else (b, a)
  
  let compare = compare
end

module TunnelMap = Map.Make(Tunnel)

type duration_map = int TunnelMap.t
type reservation_map = (int * int) list TunnelMap.t

(* ============================= *)
(* Construction du graphe        *)
(* ============================= *)

let build_duration_map transitions =
  List.fold_left
    (fun acc (a, b, duration) ->
       let tunnel = Tunnel.make a b in
       TunnelMap.add tunnel duration acc)
    TunnelMap.empty
    transitions

let get_duration duration_map a b =
  let tunnel = Tunnel.make a b in
  match TunnelMap.find_opt tunnel duration_map with
  | Some d -> d
  | None ->
      failwith
        (Printf.sprintf "Tunnel introuvable entre '%s' et '%s'" 
           (String.trim a) (String.trim b))

(* ============================= *)
(* Gestion des réservations      *)
(* ============================= *)

let is_free intervals start duration =
  let end_time = start + duration in
  not (List.exists (fun (s, e) ->
    not (end_time <= s || start >= e)
  ) intervals)

let rec find_free_slot intervals start duration =
  if is_free intervals start duration then start
  else find_free_slot intervals (start + 1) duration

let reserve_tunnel reservations tunnel start duration =
  let intervals =
    match TunnelMap.find_opt tunnel reservations with
    | Some l -> l
    | None -> []
  in
  let new_interval = (start, start + duration) in
  TunnelMap.add tunnel (new_interval :: intervals) reservations

(* ============================= *)
(* Ordonnancement d'un trajet    *)
(* ============================= *)

let schedule_path duration_map reservations path earliest_start =
  let rec aux current_time acc_times reservs = function
    | [] | [_] ->
        (List.rev acc_times, current_time, reservs)
    | src :: dst :: rest ->
        let tunnel = Tunnel.make src dst in
        let duration = get_duration duration_map src dst in
        
        let intervals =
          match TunnelMap.find_opt tunnel reservs with
          | Some l -> l
          | None -> []
        in
        
        let departure_time = find_free_slot intervals current_time duration in
        let arrival_time = departure_time + duration in
        
        let new_reservs = reserve_tunnel reservs tunnel departure_time duration in
        
        aux arrival_time (departure_time :: acc_times) new_reservs (dst :: rest)
  in
  aux earliest_start [] reservations path

(* ============================= *)
(* CORRECTION: Ordonnancement PARALLÈLE avec algorithme glouton *)
(* ============================= *)

(* État d'un chemin en cours d'ordonnancement *)
type path_state = {
  original_index : int;          (* Index dans la liste originale *)
  full_path : string list;       (* Chemin complet *)
  remaining : string list;       (* Segments restants à ordonnancer *)
  departure_times : int list;    (* Temps de départ accumulés *)
  current_time : int;            (* Temps actuel (arrivée au dernier nœud) *)
}

(**
   Stratégie: On ordonnance tous les chemins en parallèle.
   À chaque itération, on choisit le prochain segment à ordonnancer
   parmi TOUS les chemins qui ont encore des segments à traiter.
   On choisit celui qui peut partir le plus tôt.
*)
let schedule_all_paths_parallel duration_map paths =
  
  (* Initialise les états *)
  let initial_states = List.mapi (fun i path ->
    let clean_path = List.map String.trim path in
    {
      original_index = i;
      full_path = clean_path;
      remaining = clean_path;
      departure_times = [];
      current_time = 0;
    }
  ) paths in
  
  (* Ordonnance glouton: à chaque étape, prend le segment qui peut partir le plus tôt *)
  let rec schedule_greedy reservations states completed max_time =
    (* Filtre les chemins qui ont encore des segments *)
    let active_states = List.filter (fun s ->
      match s.remaining with
      | [] | [_] -> false
      | _ -> true
    ) states in
    
    if active_states = [] then
      (* Tous les chemins sont terminés *)
      let sorted = List.sort (fun s1 s2 -> 
        compare s1.original_index s2.original_index
      ) completed in
      let results = List.map (fun s -> 
        (s.full_path, List.rev s.departure_times)
      ) sorted in
      (results, max_time)
    else
      (* Pour chaque état actif, calcule quand son prochain segment peut partir *)
      let evaluations = List.map (fun state ->
        match state.remaining with
        | src :: dst :: _ ->
            let tunnel = Tunnel.make src dst in
            let duration = get_duration duration_map src dst in
            let intervals = match TunnelMap.find_opt tunnel reservations with
              | Some l -> l
              | None -> []
            in
            let earliest = find_free_slot intervals state.current_time duration in
            (* PRIORITÉ = temps d'arrivée au tunnel (current_time), pas temps de départ *)
            (state, tunnel, duration, earliest, state.current_time)
        | _ -> failwith "Impossible: état actif sans segment"
      ) active_states in
      
      (* Choisit le segment avec la PLUS PETITE priorité (arrive en premier au tunnel) *)
      (* En cas d'égalité, prend celui qui peut partir le plus tôt *)
      let (best_state, best_tunnel, best_duration, best_start, _) =
        List.fold_left (fun (bs, bt, bd, bst, bp) (s, t, d, st, p) ->
          if p < bp || (p = bp && st < bst) then (s, t, d, st, p) 
          else (bs, bt, bd, bst, bp)
        ) (List.hd evaluations) (List.tl evaluations)
      in
      
      let arrival = best_start + best_duration in
      
      (* Met à jour les réservations *)
      let new_reservations = reserve_tunnel reservations best_tunnel best_start best_duration in
      
      (* Met à jour l'état du chemin ordonnancé *)
      let updated_state = {
        best_state with
        remaining = List.tl best_state.remaining;
        departure_times = best_start :: best_state.departure_times;
        current_time = arrival;
      } in
      
      (* Vérifie si ce chemin est terminé *)
      let (new_completed, new_states) = 
        match updated_state.remaining with
        | [] | [_] -> 
            (* Chemin terminé *)
            (updated_state :: completed, 
             List.filter (fun s -> s.original_index <> best_state.original_index) states)
        | _ -> 
            (* Chemin en cours *)
            (completed, 
             List.map (fun s -> 
               if s.original_index = best_state.original_index 
               then updated_state 
               else s
             ) states)
      in
      
      let new_max = max max_time arrival in
      
      schedule_greedy new_reservations new_states new_completed new_max
  in
  
  schedule_greedy TunnelMap.empty initial_states [] 0

(* VERSION SIMPLE: ordonnancement séquentiel mais en parallèle *)
let schedule_all_paths_simple duration_map paths =
  let rec aux reservs acc_results max_time = function
    | [] ->
        (List.rev acc_results, max_time)
    | path :: rest ->
        let clean_path = List.map String.trim path in
        
        (* TOUS partent à t=0 ! *)
        let (departure_times, end_time, new_reservs) =
          schedule_path duration_map reservs clean_path 0
        in
        
        let new_max = max max_time end_time in
        
        aux new_reservs ((clean_path, departure_times) :: acc_results) new_max rest
  in
  aux TunnelMap.empty [] 0 paths

(* ============================= *)
(* Fonction principale Phase 2   *)
(* ============================= *)

let solve_phase2 filename =
  try
    let (transitions, paths) = Analyse.analyse_file_2 filename in
    let duration_map = build_duration_map transitions in
    
    (* Utilise la version parallèle optimisée *)
    let (solutions, total_time) = schedule_all_paths_parallel duration_map paths in
    
    Analyse.output_sol_2 solutions;
    Printf.printf "%d\n" total_time
    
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