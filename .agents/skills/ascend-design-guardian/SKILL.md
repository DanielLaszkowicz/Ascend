---
name: ascend-design-guardian
description: Użyj przy każdej zmianie ekranu Ascend, układu SwiftUI, nawigacji, karty, ilustracji, typografii, ikony, animacji lub interakcji. Obejmuje także wygląd Atlasu i czytnika.
---

# Spójność interfejsu Ascend

1. Przeczytaj `iOS/docs/DESIGN_SYSTEM.md`, `iOS/App/Design.swift`, komponent zmieniany i jego użycia. Porównaj z sąsiednim ekranem. Przy Odkrywaj sprawdź też `iOS/docs/DISCOVER_DESIGN_SYSTEM.md`, `Courses.swift` i `Editorial.swift`. Ustal najwęższy zakres zmiany.
2. Przed edycją odtwórz przepływ na iPhonie 16 Pro Max. Zapisz zrzut, stan danych testowych, wersję systemu, rozmiar tekstu i kroki. Przygotuj [macierz kontroli](references/ekran.md). Jeśli brakuje stanu początkowego, odtwórz go w osobnej kopii lub zgłoś brak dowodu.
3. Użyj istniejących tokenów DS, hierarchii tekstu, ikon, ciemnych powierzchni, akcentów kategorii i ilustracji. Sprawdź wspólne komponenty przed dodaniem wariantu. Stosuj natywne API zgodne z targetem. Weryfikuj Dynamic Type, nazwy, role, wartości i kolejność VoiceOver oraz ograniczenie ruchu. Przy zmianie kamery lub nawigacji mapy dołącz `$ascend-atlas-engineer`.
4. Po edycji powtórz macierz na tym samym modelu i danych. Zapisz porównywalne zrzuty i wykonaj rzeczywistą akcję z kontrolą rezultatu, nawigacji wstecz oraz zachowania stanu. Prototyp z Figmy jest punktem odniesienia.

## Warunek zakończenia

Pokaż parę przed/po, wynik dla każdego z pięciu stanów, test interakcji i kontrole dostępności. Wskaż odstępstwa z uzasadnieniem. Sam mockup, kompilacja lub pojedynczy obraz nie potwierdzają działania. Braki oznacz jako niewykonane.
