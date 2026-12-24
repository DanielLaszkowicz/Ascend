# Atlas kompetencji · Ascend 2.2.1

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

Stuknięcie obszaru otwiera jego sieć. Stuknięcie podkategorii centruje ją, kolejne odsłania listę. Strzałka w panelu prowadzi do listy wybranego obszaru, listy gałęzi albo szczegółów konkretnej kompetencji. Z listy obszaru można też otworzyć podpisaną ścieżkę Academy. Wybranie nazwy z lupki przywraca potrzebną kategorię, jeżeli filtr ją wygasił. Przytrzymanie celownika otwiera skróty. W Warstwach są alternatywna lista bez gestów, poprzedni program i historia nauki. Dostęp do TopicScreen i do odsyłaczy ascend://topic pozostaje dostępny przez Player. World i StarMap zachowują dawne zależności.

## Stan

Klucz ascend.atlas.v2 w UserDefaults zawiera skalę, środek, jeden wybrany identyfikator, ostatnią kompetencję oraz warstwy. Jeżeli istnieje tylko zapis v1, aplikacja odzyskuje identyfikatory i filtry, po czym dopasowuje kadr do nowych współrzędnych. Stary wpis pozostaje na miejscu. Kamera jest zapisywana po ustaleniu pozycji, po zmianie warstw i przy opuszczeniu widoku. Uszkodzony zapis lub usunięte ID powodują powrót do widoku ogólnego. Konfiguracje symulatora używają kluczy z sufiksem testowym. Zawartość poprzedniego zapisu Academy i Player pozostaje w oryginalnym miejscu.

## Diagnostyka

W kompilacji DEBUG otwórz Warstwy i przewiń do Diagnostyki. Dostępne są współrzędne, skala, poziom, liczniki, ostatni czas rysowania, obwiednie, punkty załamań, skróty i reset. Siatkę wyłącza się w sekcji Na mapie. Urządzeniem referencyjnym pozostaje iPhone 16 Pro Max w pionie.

- [Schemat grafu](ATLAS_GRAPH_SCHEMA.md)
- [Kamera i gesty](ATLAS_SEMANTIC_ZOOM.md)
- [Zasoby](ATLAS_ILLUSTRATIONS.md)
- [Postęp](ATLAS_PROGRESS.md)
- [Weryfikacja wersji 2.2.1](ASCEND_2_2_1_CHECKPOINT.md)
- [Archiwum 2.2.0](ATLAS_VISUAL_QA.md)
