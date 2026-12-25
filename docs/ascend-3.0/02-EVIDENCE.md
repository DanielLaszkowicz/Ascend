# Indeks dowodów z iPhone’a 16 Pro Max

Lokalny katalog poza repozytorium — `~/Documents/ChatGPT/Ascend/Ascend-3.0-Audit/`. Materiał z symulatora, demonstracyjne stany. Zrzuty są prywatne. Nie importować ich automatycznie do usług zewnętrznych. Zawarte w aplikacji nazwy produktów, kwoty i opisy zdrowotne dokumentują wygląd interfejsu. Nie zweryfikowano ich aktualności.

[Wyniki i reprodukcja](02-RUNTIME.md) · [Katalog ekranów](02-CURRENT-STATE-AUDIT.md) · [Dostępność](25-ACCESSIBILITY.md) · [Pomiary](24-PERFORMANCE.md)

## 62 załączniki XCTest

Nazwę pliku tworzą prefiks, łącznik, wymieniona nazwa oraz rozszerzenie PNG małymi literami. Przykład `testEditorial-Wynik.png`. Obejrzano wizualnie arkusze wszystkich 62 kadrów w rozdzielczości źródłowej 1320 × 2868 px, pomniejszone na potrzeby przeglądu. Liczba kadrów nie jest liczbą unikatowych ekranów.

|Prefiks|Liczba|Nazwy kadrów|Zakres|
|---|---:|---|---|
|testAtlas|10|Career, Course, Detail, Layers, Overview, Plan, Price, Return, Search, ZoomOut|Trasa od mapy przez kurs do planu|
|testAtlasPolish|10|Appearance, Career, Fitness, Focus, Intermediate, Overview, Recovery, Relationships, ReturnOverview, Style|Dziedziny, powrót i skala pośrednia|
|testCategories|6|Dla Ciebie, Forma, Kariera, Relacje, Styl, Wygląd|Sześć filtrów katalogu|
|testEditorial|16|Dalej, Discover, Kariera, Kontynuacja, Kurs, Planowanie, Powrot, Pozycja, Praktyka, Quiz, Sciezka, Spis, Wnioski, Wynik, Zadanie, Zapisane|Wznowienie, quiz, praktyka, następny kurs|
|testFreshSimulator|5|Badania, Drzewo, Dzisiaj, Leki, Mapa|Zdrowie, misja i drzewo przed błędem|
|testPinchOnAtlas|1|Pinch|Kamera po geście|
|testPolish|3|Biblioteka, Dodany, Odczyt|Artykuły i propozycja planu|
|testReadStatus|4|KoniecSciezki, Koszula, PoCofnieciu, Sciezka|Przeczytany kurs i koniec ścieżki|
|testRoutineDay|1|Przelozenie|Przeniesione wystąpienie i dzisiejsza rutyna|
|testToday|6|Czas, Lekki, Manual, Refleksja, Today, Tryby|Plan ręczny, tryb, czas, refleksja|


Poza obrazami pliki summary.json i tests.json dokumentują wynik główny. Pliki fresh-hierarchy.txt i fresh-ax.txt dokumentują niezaliczone przejście. Próba diagnostyczna jest oddzielona od zestawu oryginalnego.

## Kadry dodatkowe rejestrowane przez simctl

Odrębne momenty tej samej sesji, w tym stany przejściowe i powtórzenia widoków z XCTest. Punktem odniesienia dla nazwy ekranu jest treść kadru. Ze względu na opóźnienie przechwytywania nie należy wyliczać czasu reakcji z czasu zapisania plików.


• 01-Morning.png · 02-Empty.png · 03-Overview.png · 04-Career.png · 05-Price.png · 06-Detail.png · 07-Course.png · 07b-Return.png · 08-Search.png · 09-Layers.png

• 10-Editor.png · 11-Plan.png · 12-Transition.png · 13-Profile.png · 14-Fitness.png · 15-Recovery.png · 16-Zoom.png · 17-Look.png · 18-Training.png · 19-Sales.png

• 20-Discover.png · 21-Sciezka.png · 22-Kurs.png · 23-Spis.png · 24-Pozycja.png · 25-Kontynuacja.png · 26-Powrot.png · 27-Wnioski.png · 28-Praktyka.png · 29-Planowanie.png

• 30-Quiz.png · 31-Wynik.png · 32-Dalej.png · 33-Zapisane.png · 34-Biblioteka.png · 35-Odczyt.png · 36-Dodany.png · 37-Koszula.png · 38-KoniecSciezki.png · 39-Przelozenie.png

## Oddzielna próba diagnostyczna

probe-AX5.png · probe-AX5Scrolled.png · probe-AfterTap.png · probe-Back.png · probe-DeepLink.png · probe-Profile.png · probe-Settled.png · probe-Tree.png · probe-Widgets.png · probe-WidgetsLower.png
