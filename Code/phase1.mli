(* ========================================================================= *)
(* PHASE 1 : Interface - Plus court chemin                                  *)
(* ========================================================================= *)

(** Type représentant une arête du graphe *)
type edge = {
  dest : string;   (** Module de destination *)
  cost : int;      (** Coût (durée) de la traversée *)
}

(** Type représentant un graphe sous forme de liste d'adjacence *)
type graph

(**
   Construit un graphe bidirectionnel à partir d'une liste de transitions.
   
   @requires transitions est une liste de (module1, module2, durée)
   @ensures retourne un graphe non orienté sous forme de liste d'adjacence
   @raises Aucune exception
*)
val build_graph : (string * string * int) list -> graph

(**
   Calcule le plus court chemin entre deux modules en utilisant l'algorithme de Dijkstra.
   
   @requires graph est un graphe valide, start et goal sont des noms de modules
   @ensures retourne (temps_minimal, chemin) où chemin est la liste des modules à traverser
   @raises Failure si aucun chemin n'existe entre start et goal
*)
val dijkstra : graph -> string -> string -> int * string list

(**
   Résout le problème de la Phase 1 : lit le fichier, calcule le plus court chemin
   et affiche le résultat.
   
   @requires filename est un chemin vers un fichier valide au format Phase 1
   @ensures affiche le chemin optimal et sa durée sur stdout
   @raises Sys_error si le fichier n'existe pas
   @raises Scanf.Scan_failure si le format du fichier est invalide
   @raises Failure si aucun chemin n'existe entre le départ et l'arrivée
*)
val solve_phase1 : string -> unit