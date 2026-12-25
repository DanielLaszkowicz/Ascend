# Ascend 3.0 • specyfikacja robocza

[Tokeny JSON](design-tokens.json) opisują propozycję wdrożenia dla iOS 17, bez instalowania fontów i modyfikacji aplikacji. Baza to [AscendDesign](../../iOS/App/Design.swift) i [reguły redakcyjne](../../iOS/docs/DISCOVER_DESIGN_SYSTEM.md). Zmiana tekstu z #F5F5F7 na cieplejszy odcień, tła z czerni na #050505 i dodatkowa powierzchnia wyróżnienia są hipotezą wizualną. Porównaj długą lekturę i dwie sąsiednie karty przed przyjęciem.

## Geometria

Pion 440 × 956 pt przy 3×. Tło może wychodzić pod wyspę i wskaźnik Home. Nagłówek i dolne akcje respektują rzeczywisty safeAreaInsets oraz klawiaturę. W prototypie przewidź 62 pt u góry i 34 pt u dołu jako rezerwę do sprawdzenia. Nie dodawaj ponownie tych rezerw wewnątrz natywnego kontenera. Zostaw 18 pt po bokach, czyli 404 pt dla karty i 364 pt dla jej treści przy paddingu 20. Czytnik ma kolumnę 392 pt. W Odkrywaj zachowaj dotychczasowe 17/19 pt do porównania z 18/20. Nie zmieniaj przycięcia ilustracji.

4 pt dzieli podpis i wartość, 8 ikonę i etykietę, 12 sąsiednie kontrolki, 16 karty, 24 sekcje. Przycisk ma minimum 44 × 44 pt, odstęp w środku 16 poziomo i 12 pionowo, większy tekst podnosi wysokość. Rogi ciągłe 22 pt, wyróżnienie 24. Jedna płaszczyzna na sekcję, bez kart w kartach. Ilustracja grafitowa dopasowana w całości, opcjonalna. Motyw po stałym ID, bez losowania. W parze z tytułem dekoracyjna ilustracja jest ukryta dla VoiceOver.

## Paleta i kontrola czytelności

Kolejne kolumny podają stosunek luminancji do tła po przeliczeniu sRGB na wartości liniowe według [WCAG 2.2](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html). Próg roboczy dla każdego aktywnego tekstu wynosi 4,5 do 1. Wyliczenie dotyczy pełnego krycia na jednolitym tle. Opacity rodzica, materiał, gradient, zdjęcie i rzeczywiste renderowanie wymagają oddzielnej próby.

|Rola|Kolor|background|surface|hero|elevated|interactive|
|---|---|---:|---:|---:|---:|---:|
|primary|#F6F2EA|18.25|17.02|16.18|15.38|14.35|
|secondary|#B8B8C0|10.34|9.64|9.17|8.71|8.13|
|muted|#96969F|6.95|6.48|6.16|5.85|5.46|
|accent|#F59D43|9.50|8.86|8.42|8.00|7.47|
|pressed|#DD8734|7.37|6.87|6.53|6.20|5.79|
|success|#8CB39A|8.76|8.17|7.77|7.38|6.89|
|warning|#E9B969|11.27|10.51|9.99|9.49|8.86|
|error|#F38F8F|8.87|8.27|7.86|7.47|6.97|
|information|#91B9DA|9.86|9.19|8.74|8.30|7.75|
|disabled|#777780|4.60|4.29|4.07|3.87|3.61|
|Wygląd|#B39BC5|8.16|7.61|7.24|6.88|6.42|
|Styl|#83B3A4|8.69|8.10|7.70|7.32|6.83|
|Kariera|#D4A55C|9.06|8.45|8.03|7.63|7.13|
|Relacje|#C68D79|7.27|6.78|6.44|6.12|5.71|
|Forma|#83A7C6|8.06|7.52|7.15|6.79|6.34|
|Zdrowie|#8CB39A|8.76|8.17|7.77|7.38|6.89|
|Osobiste|#B8B8C0|10.34|9.64|9.17|8.71|8.13|

Powierzchnie od lewej background #050505 · surface #101012 · hero #161618 · elevated #1B1B1F · interactive #212126. Background to płótno, surface zwykła sekcja, hero jeden priorytet, elevated panel nad treścią, interactive pole lub przycisk pomocniczy.

Primary służy tekstom, secondary opisom, muted metadanym. Kategorie zawsze mają podpis, nowe kategorie dziedziczą secondary do decyzji redakcyjnej. Success potwierdza zapis, warning ograniczenie, error błąd, information komunikat neutralny. Disabled wyłącznie dla nieaktywnej kontrolki, objaśnienie w secondary. Divider #FFFFFF14 jest dekoracyjny. Dla istotnej granicy stosuj muted. Overlay #00000099 oddziela modal od tła. Nie umieszczaj tekstu bezpośrednio na przyciemnieniu.

Na accent stosuj ink #050505 (9.50 do 1). Jasny primary osiąga tylko 1.92 do 1.

Na pressed stosuj ink #050505 (7.37 do 1). Jasny primary osiąga tylko 2.48 do 1.

## Typografia

Nominały w pt dla standardowego rozmiaru Large. Kolumna SwiftUI to kotwica skalowania. Przy niestandardowym rozmiarze użyj @ScaledMetric względem kotwicy.

|Styl|pt / wiersz projektu|Waga|SwiftUI|Krój|Zastosowanie|
|---|---|---|---|---|---|
|Display|40 / 46|bold|largeTitle|default|Wynik końcowy|
|Large Title|34 / 41|bold|largeTitle|default|Nazwa zakładki|
|Title 1|28 / 34|semibold|title|default|Priorytet dnia|
|Title 2|22 / 28|semibold|title2|default|Sekcja|
|Title 3|20 / 25|semibold|title3|default|Karta|
|Headline|17 / 22|semibold|headline|default|Główna akcja|
|Body|17 / 22|regular|body|default|Treść wiersza|
|Callout|16 / 21|regular|callout|default|Objaśnienie|
|Subheadline|15 / 20|medium|subheadline|default|Drugi poziom|
|Footnote|13 / 18|regular|footnote|default|Źródło i data|
|Caption|12 / 16|semibold|caption|default|Krótki podpis|
|Editorial Heading|26 / 33|semibold|title|serif|Rozdział|
|Reading Body|19 / 29|regular|body|default|Lektura|
|Numerical Statistics|32 / 38|bold|largeTitle|rounded|Licznik z monospacedDigit|

[Apple Design Resources](https://developer.apple.com/design/resources/) udostępnia SF Pro i New York dla projektowania na platformy Apple. W aplikacji wybieraj systemowy krój domyślny i systemowy serif przez Font.Design. Alternatywy to zaokrąglony wariant systemowy dla liczb i zwykły systemowy semibold zamiast szeryfu. Bez dołączania plików fontów do repozytorium i bez zakładania licencji webowej. W Figmie sprawdź lokalną dostępność i warunki licencji przed publikacją biblioteki.

Wiersze tabeli określają rytm projektu, bez sztywnych wysokości w SwiftUI. Próba „Łódź, gęślą jaźń, Źródło, ćwiczeń, 1 249,99 zł”. Porównaj Large i AX5, pogrubienie systemowe i VoiceOver. Przy znacznym powiększeniu przenieś metadane poniżej, ukryj obraz dekoracyjny i pozwól tytułowi rosnąć. Kontrola typografii w działającej wersji 3.x pozostaje otwarta.
