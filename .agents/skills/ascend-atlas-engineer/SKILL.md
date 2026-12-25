---
name: ascend-atlas-engineer
description: Użyj przy zmianie lub diagnostyce Atlasu Ascend, grafu kompetencji, wymagań misji, odblokowań, układu, kamery, zoomu, gestów, animacji i przejść między mapą a kursem lub planem.
---

# Inżynieria Atlasu

1. Odtwórz zgłoszenie na iPhonie 16 Pro Max. Zanotuj ID, filtr, postęp, skalę, środek kamery i sekwencję gestów. Przeczytaj w `iOS/docs/` pliki ATLAS_ARCHITECTURE.md, ATLAS_GRAPH_SCHEMA.md, ATLAS_PROGRESS.md, a dla kamery ATLAS_SEMANTIC_ZOOM.md. Przy widocznej zmianie zastosuj też `$ascend-design-guardian`.
2. Rozdziel hierarchię SkillGraph, powiązania tematyczne i wymagania Topic.requires. Porównaj ID, typy i krawędzie przed/po. Zachowaj topologię poza zamówioną zmianą oraz zgodność ukończonych misji z zapisami. Sprawdź [graf i scenariusz pomiarowy](references/atlas.md) przed edycją.
3. Izoluj błąd testem modelu lub rzeczywistym gestem. W `iOS/App/` rozdziel dane Skills.swift, geometrię SkillCamera.swift, rysowanie SkillMap.swift, sterowanie SkillAtlas.swift i szczegóły SkillDetail.swift. Preferuj lekki natywny Canvas/SwiftUI dla nowych elementów. Zachowaj sprawny renderer UIView/Core Graphics. Obliczaj układ poza renderowaniem, przy geście zmieniaj transformację i widoczność. Silnik 3D wymaga pomiarów i osobnej decyzji.
4. Uruchom `bash iOS/Tests/check-atlas.sh`, przy wymaganiach także check-planner.sh. Powtórz interakcje i profil po zmianie. Porównaj metryki tego samego scenariusza.

## Warunek zakończenia

Udokumentuj różnice grafu, osiągalność, odblokowania oraz regresję na starym zapisie testowym. Podaj wyniki gestów, przejść i pomiarów przed/po z plikami dowodowymi. Brak pomiaru oznacz jako brak weryfikacji. Nie wyprowadzaj FPS z czasu kompilacji lub samego testu modelu.
