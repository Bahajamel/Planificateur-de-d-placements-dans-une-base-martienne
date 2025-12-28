Test de la phase 3 : 
cas_simple.txt : Chemins disjoints
P1 calcule A→B→C (15 min)
P2 calcule D→E→F (14 min)
Pas de conflit (tunnels différents), les deux partent à 0
Makespan = max(15, 14) = 15
conflit.txt : Conflit - Même chemin optimal
Les deux personnes calculent le même chemin A→B→C
Doivent s'ordonnancer : P1 (0-10-25), P2 (10-25-40)
Makespan = 40
choix.txt : Choix de chemin optimal
P1 : A→C, deux chemins possibles (A→B→C=18 vs A→D→C=11), choisit A→D→C
P2 : A→E, chemin optimal A→D→C→E (18 min)
P2 doit attendre A→D libre (part à 5)
Makespan = 24
graphe_lineaire.txt : Graphe linéaire - Ordonnancement séquentiel
Les 3 personnes calculent le même chemin A→B→C→D
File d'attente obligatoire sur le chemin unique
P1 arrive à 22, P2 arrive à 32, P3 arrive à 42
Makespan = 42
bidirectionnel.txt : Bidirectionnalité - Sens opposés
P1 : A→B→C→D→E (29 min)
P2 : E→D→C→B→A (sens inverse)
P2 bloquée à C en attendant que P1 libère B↔C (de 5 à 18)
Makespan = 36
graphe_multiple_chemin.txt : Graphe avec multiples chemins