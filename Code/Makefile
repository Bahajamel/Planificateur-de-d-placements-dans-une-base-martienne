# Compilateur OCaml
OCAMLC = ocamlc

# Options (compatibles ocamlc)
OCAMLFLAGS = -g

# Exécutables
EXEC1 = phase1
EXEC2 = phase2
EXEC3 = phase3

# =========================
# Règle par défaut
# =========================
all: $(EXEC1) $(EXEC2) $(EXEC3)

# =========================
# Phase 1
# =========================
$(EXEC1): analyse.cmo phase1.cmo main_phase1.cmo
	$(OCAMLC) $(OCAMLFLAGS) -o $(EXEC1) $^

# =========================
# Phase 2
# =========================
$(EXEC2): analyse.cmo phase2.cmo main_phase2.cmo
	$(OCAMLC) $(OCAMLFLAGS) -o $(EXEC2) $^

# =========================
# Phase 3
# =========================
$(EXEC3): analyse.cmo phase1.cmo phase2.cmo phase3.cmo main_phase3.cmo
	$(OCAMLC) $(OCAMLFLAGS) -o $(EXEC3) $^


# =========================
# Analyse
# =========================
analyse.cmi: analyse.mli
	$(OCAMLC) -c analyse.mli

analyse.cmo: analyse.ml analyse.cmi
	$(OCAMLC) -c analyse.ml

# =========================
# Phase 1
# =========================
phase1.cmi: phase1.mli analyse.cmi
	$(OCAMLC) -c phase1.mli

phase1.cmo: phase1.ml phase1.cmi analyse.cmi
	$(OCAMLC) -c phase1.ml

main_phase1.cmo: main_phase1.ml phase1.cmi analyse.cmi
	$(OCAMLC) -c main_phase1.ml

# =========================
# Phase 2
# =========================
phase2.cmi: phase2.mli analyse.cmi
	$(OCAMLC) -c phase2.mli

phase2.cmo: phase2.ml phase2.cmi analyse.cmi
	$(OCAMLC) -c phase2.ml

main_phase2.cmo: main_phase2.ml phase2.cmi analyse.cmi
	$(OCAMLC) -c main_phase2.ml

# =========================
# Phase 3
# =========================
phase3.cmi: phase3.mli analyse.cmi
	$(OCAMLC) -c phase3.mli

phase3.cmo: phase3.ml phase3.cmi analyse.cmi
	$(OCAMLC) -c phase3.ml

main_phase3.cmo: main_phase3.ml phase3.cmi analyse.cmi
	$(OCAMLC) -c main_phase3.ml

# =========================
# Nettoyage
# =========================
clean:
	rm -f *.cmo *.cmi $(EXEC1) $(EXEC2) $(EXEC3)

.PHONY: all clean
