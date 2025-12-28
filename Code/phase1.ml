(* ========================= *)
(* Phase 1 : Plus court chemin *)
(* ========================= *)
open Analyse
module StringMap = Map.Make(String)

(* ---------- Types ---------- *)

type edge = {
  dest : string;
  cost : int;
}

type graph = edge list StringMap.t

(* ---------- Construction du graphe ---------- *)

(*
 @requires transitions est une liste de (module1, module2, durée)
 @ensures retourne un graphe non orienté sous forme de liste d’adjacence
*)
let build_graph transitions =
  let add_edge g a b c =
    let edges =
      match StringMap.find_opt a g with
      | Some l -> l
      | None -> []
    in
    StringMap.add a ({ dest = b; cost = c } :: edges) g
  in
  List.fold_left
    (fun g (a, b, c) ->
       let g = add_edge g a b c in
       let g = add_edge g b a c in
       g)
    StringMap.empty
    transitions


(* ---------- Dijkstra ---------- *)

(*
 @requires start et goal sont des modules existants
 @ensures retourne (temps_minimal, chemin)
 @raises Failure si aucun chemin n’existe
*)
let dijkstra graph start goal =
  let rec extract_min dist visited =
    StringMap.fold
      (fun node d acc ->
         if List.mem node visited then acc
         else
           match acc with
           | None -> Some (node, d)
           | Some (_, dmin) when d < dmin -> Some (node, d)
           | _ -> acc)
      dist
      None
  in

  let rec loop dist prev visited =
    match extract_min dist visited with
    | None -> raise (Failure "Aucun chemin")
    | Some (u, du) ->
        if u = goal then (dist, prev)
        else
          let visited = u :: visited in
          let neighbors =
            match StringMap.find_opt u graph with
            | Some l -> l
            | None -> []
          in
          let dist, prev =
            List.fold_left
              (fun (dmap, pmap) e ->
                 let alt = du + e.cost in
                 let dv =
                   match StringMap.find_opt e.dest dmap with
                   | Some v -> v
                   | None -> max_int
                 in
                 if alt < dv then
                   ( StringMap.add e.dest alt dmap,
                     StringMap.add e.dest u pmap )
                 else (dmap, pmap))
              (dist, prev)
              neighbors
          in
          loop dist prev visited
  in

  let dist =
    StringMap.add start 0 StringMap.empty
  in
  let prev = StringMap.empty in
  let dist, prev = loop dist prev [] in

  (* Reconstruction du chemin *)
  let rec build_path acc v =
    if v = start then v :: acc
    else
      let p = StringMap.find v prev in
      build_path (v :: acc) p
  in

  let time = StringMap.find goal dist in
  let path = build_path [] goal in
  time, path

(* ---------- Fonction principale phase 1 ---------- *)

let solve_phase1 filename =
  let transitions, (start, goal) = analyse_file_1 filename in
  let graph = build_graph transitions in
  let time, path = dijkstra graph start goal in
  output_sol_1 time path
