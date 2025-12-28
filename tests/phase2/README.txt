Tests de la Phase 2 (Ordonnancement)

test1.txt :Chemins disjoints ,  ordonnancement sans conflit
conflit_sur_tunnel.txt : gestion des conflits sur les tunnels
tunnel_inexistant.txt : gestion d’un tunnel inexistant
reversed.txt : 
P1 : A→B (0-10) , B->C (14-22) , C→D ( 22-28)  termine à 28
P2 : D→C (0-6),  C→B (6-14), B→A (14-24)
Conflit sur B↔C : P1 bloquée à  B jusqu'à 14 
Makespan = 28
croisement_de_chemins.txt : Les deux chemins partagent A→B, puis divergent
linear3.txt : File d'attente sur un chemin unique avec chemins complets
