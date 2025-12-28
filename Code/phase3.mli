(* ========================================================================= *)
(* PHASE 3 : Interface - Planification autonome                             *)
(* ========================================================================= *)

(**
   Calcule automatiquement les chemins optimaux pour chaque personne
   en utilisant l'algorithme de Dijkstra.
   
   @requires graph graphe construit avec Phase1.build_graph,
             pairs liste de (départ, arrivée) pour chaque personne
   @ensures retourne la liste des chemins calculés (liste de listes de modules)
   @raises Failure si un chemin n'existe pas entre un couple (départ, arrivée)
*)
val compute_paths : Phase1.graph -> (string * string) list -> string list list

(**
   Résout le problème de la Phase 3 : planification complète automatique.
   
   Algorithme :
   1. Lecture du fichier (transitions + couples départ/arrivée)
   2. Construction du graphe
   3. Calcul des plus courts chemins pour chaque personne (Phase 1)
   4. Ordonnancement des chemins avec gestion des conflits (Phase 2)
   5. Affichage des résultats
   
   @requires filename est un chemin vers un fichier valide au format Phase 3
   @ensures affiche les chemins ordonnancés avec timestamps et le makespan sur stdout
   @raises Sys_error si le fichier n'existe pas
   @raises Scanf.Scan_failure si le format du fichier est invalide
   @raises Failure si un chemin n'existe pas ou un tunnel est inexistant
*)
val solve_phase3 : string -> unit