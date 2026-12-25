# Atlas · mapa działań i kompetencji

Źródło danych to [manifest SkillGraph](../../iOS/App/Skills.swift#L90). Wyodrębnienie pól z lokalnych wierszy dało [94 unikalne ID](27-atlas.csv), 5 dziedzin, 15 gałęzi, 74 liście i 89 relacji rodzica. 107 unikalnych nieskierowanych par tematycznych po deduplikacji, bez obcego ID w polu relacji. Odwołania obejmują 30 kursów i 78 poprawnych ID tematów. **Nie zmieniono grafu.**

|Pokrycie liści|Liczba|Treść panelu po wyborze|
|---|---:|---|
|Kurs i temat|20|Najbliższy krok kursu, niżej dostępna misja|
|Tylko kurs|25|Wznów lub przećwicz|
|Tylko temat|25|Dostępna misja albo przejdź do wymagań|
|Bez obu|4|Zaproponuj własną praktykę lub powiązany temat|

Ostatnia grupa to batna, concessions, mass i recognize. **P2, luka treści.** Sam pusty licznik sugerowałby zaległość. Zachować „mapę wiedzy” i przygotować pierwszą decyzję negocjacyjną dla batna. Wymogi misji pochodzą wyłącznie z [Topic.requires i ready](../../iOS/Shared/Plan.swift#L59). Ani przerywana linia relacji, ani pozycja w drzewie nie blokuje lektury.

## Specyfikacja widoków i gestów

Zachować [projekcję i poziomy](../../iOS/App/SkillCamera.swift#L43), [obsługę gestów](../../iOS/App/SkillMap.swift#L246) i [reguły v2.2.1](../../iOS/docs/ATLAS_SEMANTIC_ZOOM.md). Poniższe kryteria opisują docelowe zachowanie na 440 × 956 pt. Weryfikacja statyczna nie potwierdza płynności.

|Kontekst|Na płótnie i w panelu|Akcja i wyjście|
|---|---|---|
|Świat, z < 0,37|Pięć nazw, sylwetki 2A, bez długich relacji|Stuk w dziedzinę dopasowuje obszar. Celownik wraca do pełnego kadru.|
|Dziedzina|Trzy gałęzie i symbole. Panel z liczbą unikalnych kursów.|Wybierz gałąź lub listę. Zmiana kategorii dopasowuje nową dziedzinę.|
|Gałąź|Pierwszeństwo etykiety wyboru, potem sąsiadów bez kolizji|Pierwszy stuk centruje, ponowny otwiera listę. Powrót zachowuje skalę.|
|Kompetencja, wybór i z ≥ 0,825|Nazwa, rodzic i maksymalnie trzy kolejne relacje. Płynne wygaszanie od 0,72 do 0,93.|Panel → szczegóły → pełna lista relacji, kursów i praktyk.|
|Wyszukiwanie i filtr|Wyniki z nazw, synonimów i kursów. Dla pustej listy „Wyczyść filtry”.|Wybór spoza filtra odsłania kategorię. Proponowany komunikat „Pokazano też Relacje” z opcją cofnięcia.|
|Polecana droga, propozycja|Wyróżniona linia i numery kroków, opis powodu w panelu|Przykład needs → listen → sales3 → praktyka. To ścieżka nauki ponad grafem. Ukrycie nie zmienia ukończeń.|

Pan jednym palcem z oporem przy granicy. Pinch zachowuje punkt świata pod bieżącym środkiem palców, uwzględnia zmianę panelu, ogranicza skalę do zakresu od dopasowania do 1,25. Po puszczeniu korygować środek bez skoku skali. Podwójne stuknięcie w szczególe wraca do dziedziny, poza nim wybiera trafiony węzeł. Na pustym tle poza światem dopasowuje świat, w świecie przybliża okolicę najbliższego widocznego symbolu. Jeden gest przerywa poprzednią animację kamery. Celownik dopasowuje kontekst, przytrzymanie oferuje skróty. Alternatywą bez gestów jest lista w Warstwach.

## Propozycje stanów

- Wybrany obiekt ma narożniki i nazwę. Rozpoczęty ma łuk i tekst „1 z 2 kursów”. Zakończony komplet kursów ma znacznik „Kursy ukończone”. Obok osobna liczba praktyk. Ten sam kurs w dwóch miejscach liczymy raz w obrębie dziedziny. Nie przyznawać punktów za otwieranie.
- Kłódka dotyczy konkretnej misji z nazwanym wymaganiem. Odblokowanie po potwierdzonym zapisie zmienia ikonę i opis w 200 ms, bez przeniesienia kamery. Przy ograniczeniu ruchu natychmiast. Cofnięcie ukończenia przelicza dostęp, zachowuje historię. VoiceOver ogłasza zmianę raz.
- Powrót z kursu przywraca ID, filtr, środek i skalę. Oddzielny przycisk „Pokaż na mapie” świadomie przenosi do innej kompetencji. Usunięty węzeł prowadzi do stabilnego rodzica lub świata. Ukrycie etykiety usuwa także niewidoczny cel dotyku.

**P1 przed rozbudową, ryzyko strukturalne.** [SkillLayout](../../iOS/App/SkillCamera.swift#L139) łączy pięć punktów z dziedzinami przez zip. Szósta nie otrzyma środka. Czwarta gałąź również nie ma osobnego wariantu układu. Zachować UIView/Core Graphics i buforowaną geometrię. Najpierw prototyp danych 150 i 300 węzłów poza aplikacją, osobne podgrupy i test dostępności każdego ID w liście oraz mapie. Do tego czasu nowe obszary pozostają w katalogu.

Scenariusz odbioru po przyszłej zmianie: zapisać z, środek, filtr i zaznaczenie listen, przejść do sales3, dodać practice-sales3, powrócić i ponownie uruchomić. Sprawdzić jeden wpis, zgodność kamery, odblokowanie zależnego tematu na osobnym zapisie, wyszukanie „sluchanie”, pinch przez oba progi, przerwanie gestem i zachowanie w trybie Reduce Motion. Mierzyć czas rysowania i opóźnienie klatek na tym samym urządzeniu i scenariuszu.

## Próba alternatywy bez gestów

[Atlas lokalny](atlas.html) • [świat](atlas-world.png) • [dane odczytane z dwóch CSV](atlas-data.js). Wybierz Karierę i Sprzedaż, przejdź do Badania potrzeb, następnie proponowaną drogą do Słuchania. Wróć po kursie. Filtr „Bez materiału” dotyczy liści bez kursu i tematu. Filtry postępu używają wyłącznie dwóch syntetycznych przypisań. Prototyp nie używa prywatnego stanu, nie zapisuje grafu i nie realizuje pinch. Test [verify-atlas.cjs](verify-atlas.cjs) sprawdza przejście po wszystkich rodzicach, otwarcie kursów, filtr braków i powrót do zapytania.
