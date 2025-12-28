(** ========================================================================= *)
(** PHASE 2 : Interface pour l'ordonnancement de déplacements multiples     *)
(** ========================================================================= *)

(** Module pour représenter et manipuler les tunnels *)
module Tunnel : sig
  (** Type abstrait représentant un tunnel bidirectionnel *)
  type t
  
  (** [make a b] crée un tunnel entre les modules [a] et [b].
      Les noms sont nettoyés (trim) et normalisés pour garantir
      que (make a b) = (make b a) *)
  val make : string -> string -> t
  
  (** Fonction de comparaison pour utiliser Tunnel dans un Map *)
  val compare : t -> t -> int
end

(** Module Map avec Tunnel comme clé *)
module TunnelMap : Map.S with type key = Tunnel.t

(** Type représentant une map tunnel -> durée de traversée *)
type duration_map = int TunnelMap.t

(** Type représentant les réservations: 
    chaque tunnel est associé à une liste d'intervalles [start, end) occupés *)
type reservation_map = (int * int) list TunnelMap.t

(** {1 Construction du graphe} *)

(** [build_duration_map transitions] construit une map tunnel -> durée
    à partir d'une liste de transitions.
    @param transitions liste de triplets (module1, module2, durée)
    @return une map associant chaque tunnel à sa durée de traversée *)
val build_duration_map : (string * string * int) list -> duration_map

(** [get_duration duration_map a b] retourne la durée du tunnel entre [a] et [b].
    @param duration_map la map des durées
    @param a nom du premier module
    @param b nom du second module
    @return la durée de traversée
    @raise Failure si le tunnel n'existe pas dans la map *)
val get_duration : duration_map -> string -> string -> int

(** {1 Gestion des réservations} *)

(** [is_free intervals start duration] vérifie si l'intervalle 
    [start, start+duration) est libre (ne chevauche aucun intervalle existant).
    @param intervals liste d'intervalles déjà réservés
    @param start temps de début souhaité
    @param duration durée de l'occupation
    @return true si l'intervalle est libre, false sinon *)
val is_free : (int * int) list -> int -> int -> bool

(** [find_free_slot intervals start duration] trouve le premier créneau libre
    à partir de [start] pour une occupation de [duration].
    @param intervals liste d'intervalles déjà réservés
    @param start temps de début minimum
    @param duration durée de l'occupation
    @return le premier temps t >= start où [t, t+duration) est libre *)
val find_free_slot : (int * int) list -> int -> int -> int

(** [reserve_tunnel reservations tunnel start duration] ajoute une réservation
    pour [tunnel] sur l'intervalle [start, start+duration).
    @param reservations état actuel des réservations
    @param tunnel le tunnel à réserver
    @param start temps de début de la réservation
    @param duration durée de l'occupation
    @return les réservations mises à jour *)
val reserve_tunnel : reservation_map -> Tunnel.t -> int -> int -> reservation_map

(** {1 Types pour l'ordonnancement} *)

(** État d'un chemin en cours d'ordonnancement *)
type path_state = {
  original_index : int;          (* Index dans la liste originale *)
  full_path : string list;       (* Chemin complet *)
  remaining : string list;       (* Segments restants à ordonnancer *)
  departure_times : int list;    (* Temps de départ accumulés *)
  current_time : int;            (* Temps actuel *)
}

(** {1 Ordonnancement} *)

(** [schedule_path duration_map reservations path earliest_start] ordonnance
    un chemin en tenant compte des réservations existantes.
    @param duration_map map des durées des tunnels
    @param reservations état actuel des réservations
    @param path liste de modules formant le chemin
    @param earliest_start temps de départ minimum
    @return un triplet (temps_départs, temps_arrivée_finale, nouvelles_réservations)
            où temps_départs est la liste des temps de départ pour chaque segment
    @raise Failure si un tunnel du chemin n'existe pas *)
val schedule_path : 
  duration_map -> 
  reservation_map -> 
  string list -> 
  int -> 
  (int list * int * reservation_map)

(** [schedule_all_paths_parallel duration_map paths] ordonnance tous les chemins
    en parallèle avec un algorithme glouton. À chaque étape, ordonnance le segment
    dont la personne arrive en premier au tunnel (priorité FIFO).
    @param duration_map map des durées des tunnels
    @param paths liste de chemins (chaque chemin est une liste de modules)
    @return un couple (solutions, temps_total) où solutions est une liste de
            (chemin, temps_départs) et temps_total est le temps du dernier arrivé
    @raise Failure si un tunnel d'un chemin n'existe pas *)
val schedule_all_paths_parallel : 
  duration_map -> 
  string list list -> 
  ((string list * int list) list * int)

(** [schedule_all_paths_simple duration_map paths] ordonnance tous les chemins
    dans l'ordre d'arrivée (version simple sans optimisation).
    @param duration_map map des durées des tunnels
    @param paths liste de chemins (chaque chemin est une liste de modules)
    @return un couple (solutions, temps_total) où solutions est une liste de
            (chemin, temps_départs) et temps_total est le temps du dernier arrivé
    @raise Failure si un tunnel d'un chemin n'existe pas *)
val schedule_all_paths_simple : 
  duration_map -> 
  string list list -> 
  ((string list * int list) list * int)

(** {1 Fonction principale} *)

(** [solve_phase2 filename] résout le problème Phase 2 à partir d'un fichier.
    Lit le fichier, construit le graphe, ordonnance les déplacements et
    affiche la solution sur stdout.
    @param filename chemin vers le fichier d'entrée au format Phase 2
    @raise Sys_error si le fichier n'existe pas ou n'est pas accessible
    @raise Scanf.Scan_failure si le format du fichier est invalide
    @raise Failure si un chemin contient un tunnel inexistant *)
val solve_phase2 : string -> unit