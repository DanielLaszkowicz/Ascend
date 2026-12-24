# Atlas kompetencji · Ascend 2.2

Ekran centralnej zakładki zajmuje jeden SkillMap osadzony przez LiveAtlas w SwiftUI. UIKit rozpoznaje gesty. Core Graphics rysuje tło, przewody, tekst, symbole i obrazy w tym samym układzie współrzędnych. Osobny kontekst rysowania daje kontrolę nad geometrią bez tworzenia kilkudziesięciu osobnych widoków SwiftUI na klatkę. CADisplayLink działa podczas animacji kamery i zostaje odłączony po jej zakończeniu. Zmiany położenia w trakcie gestu nie trafiają do Journal.

| Plik | Odpowiedzialność |
|---|---|
| App/Skills.swift | Deklaracje węzłów, wyszukiwanie, relacje, agregacja materiałów i postępu |
| App/SkillCamera.swift | Projekcja, warstwy szczegółowości, odtwarzanie stanu, geometria docelowa |
| App/SkillMap.swift | Rozpoznawanie dotknięć, kadrowanie, animacje, rysowanie, elementy VoiceOver |
| App/SkillAtlas.swift | Stan sesji, nagłówek, centrowanie, panel, powłoka arkuszy |
| App/SkillDetail.swift | Lista, warstwy, diagnostyka, materiały i akcje planowania |
| App/Ascend.swift | Zakładka Ascend, Player.showSkill, przejścia do starszych tematów |
| App/DayEditor.swift, App/Planner.swift, App/Lesson.swift | Powrót z zadania i kursu, opcjonalne powiązanie DayItem |

## Nawigacja

Stuknięcie obszaru otwiera jego sieć. Stuknięcie podkategorii centruje ją, kolejne odsłania listę. Strzałka w panelu prowadzi do ścieżki Academy, listy gałęzi albo szczegółów konkretnej kompetencji. Wybranie nazwy z lupki przywraca potrzebną kategorię, jeżeli filtr ją wygasił. Przytrzymanie celownika otwiera skróty. W Warstwach są alternatywna lista bez gestów, poprzedni program i historia nauki. Dostęp do TopicScreen i do odsyłaczy ascend://topic pozostaje dostępny przez Player. World i StarMap zachowują dawne zależności.

## Stan

Klucz ascend.atlas.v1 w UserDefaults zawiera zoom, środek, obszar, gałąź, aktualną i ostatnią kompetencję, wybór kategorii i filtry. Kamera jest zapisywana po ustaleniu pozycji, po zmianie warstw i danych oraz przy opuszczeniu widoku. Uszkodzony zapis lub usunięte ID powodują powrót do widoku ogólnego. Konfiguracje symulatora używają kluczy z sufiksem testowym. Zawartość poprzedniego zapisu Academy i Player pozostaje w oryginalnym miejscu.

## Diagnostyka

W kompilacji DEBUG otwórz Warstwy i przewiń do Diagnostyki. Dostępne są współrzędne, skala, poziom, liczniki, ostatni czas rysowania, obwiednie, punkty załamań, skróty i reset. Siatkę wyłącza się w sekcji Na mapie. Testy wykonuj wyłącznie w pionie na iPhonie 16 Pro Max.

- [Schemat grafu](ATLAS_GRAPH_SCHEMA.md)
- [Kamera i gesty](ATLAS_SEMANTIC_ZOOM.md)
- [Zasoby](ATLAS_ILLUSTRATIONS.md)
- [Postęp](ATLAS_PROGRESS.md)
- [Weryfikacja](ATLAS_VISUAL_QA.md)
