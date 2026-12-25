# Trzy kierunki • ocena projektowa

[Porównaj pięć ekranów w trzech kolumnach](directions.png) lub [przełączaj ten sam krok w pracowni](studio.html). Od lewej A, B i C. Te same dane, kolejność i przycisk pozwalają ocenić wpływ kroju, proporcji i tła. [Moodboard](03-moodboard.svg). To hipotezy do prób, bez pomiarów klienta ani kosztu GPU.

|Kryterium|A • Editorial Intelligence|B • Premium Native|C • Ascend Identity|
|---|---|---|---|
|Czytelność|Mocny tytuł, długi tytuł spycha plan|Krótszy skan listy|Wyraźny podział priorytetu i listy|
|Estetyka|Duża rycina i cienka linia|Gęstsza lista, grafika z boku|Grafit i ciepły tekst na jednej powierzchni|
|Odrębność|Magazyn|Znane wzorce iOS|2A oraz mapa rozwijają obecną markę|
|Spójność|Dobra w lekturze, słabsza dla liczb|Stabilna typografia|Potrzebna dyscyplina dwóch krojów|
|Codzienność|Więcej miejsca na opowieść|Najwięcej widocznych wierszy|Jedna decyzja ponad planem|
|Skalowanie|Ręczna kontrola łamania|Powtarzalny wiersz|Wymaga przypisanego motywu i wersji tekstowej|
|Koszt SwiftUI|Średni, skład nagłówków|Niski, List i systemowe style|Średni, istniejące Plate i DS|
|Dostępność|Ryzyko dużych tytułów|Grafika musi ustąpić tekstowi AX|Metadanych nie kodować samą barwą|
|Wydajność|Dekodowanie większej ilustracji|Mały wariant wymaga downsamplingu|Cache wariantów, bez rozmycia mapy|

**Rekomendacja C.** Zachować jego główną kartę, na ekranach z wieloma pozycjami użyć gęstości B, w czytniku sprawdzić nagłówek A. Zmienić rekomendację na B, jeśli znalezienie zadania lub jego czasu wymaga przewijania przy ustawieniu standardowym. Przy powiększeniu pisma dopuścić przewijanie i pełny tytuł.

[Oryginały 2A](../../iOS/App/Editorial2A/Production) mają przezroczyste marginesy o różnej szerokości. W porównaniu słuchawki i dymki zajmują różną część tego samego pola. Zachować proporcje, kontrolować optyczny rozmiar i nie obcinać obiektu. Nie powtarzać ryciny w sąsiednich pozycjach. W przyszłym projekcie Figma stosować syntetyczne zastępniki bez przesyłania repozytorium.

## Materiały edytowalne

[26 lokalnych SVG](svg) obejmuje [A](svg/A-Dzisiaj.svg), [B](svg/B-Dzisiaj.svg), [C](svg/C-Dzisiaj.svg) oraz 11 wariantów Dzisiaj. Każda plansza ma 440 × 956, grupy, tekst i kształty. Zachowaj strukturę katalogów, bo grafiki odwołują się do oryginałów 2A przez ścieżki względne. Osobna warstwa tekstowa na wiersz, bez Auto Layout i bez połączeń. Importer może zmienić fonty i pominąć lokalny obraz. Nie przesyłaj oryginałów ani projektu do usług. Reprodukcja przez node export-svg.cjs w katalogu dokumentacji z lokalnym Playwright i Chrome.
