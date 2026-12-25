# Academy · od lektury do zastosowania

Stan z [indeksu](../../iOS/App/Academy/index.json) i plików lekcji w checkoutcie. **5 ścieżek, 30 kursów, 31 identyfikatorów krótkich lektur**. [Spis kursów](13-kursy.csv) podaje wersję, objętość, praktykę i kompetencje. Krótkie lektury mogą być tymi samymi artykułami, więc nie sumujemy ich z 89 kartami starszej biblioteki. [Łącznik](../../iOS/App/Academy/links.json) ma 27 wpisów.

## Rozdzielenie wyników

|Pytanie użytkownika|Fakt w [Learning.swift](../../iOS/App/Learning.swift)|Decyzja projektowa|
|---|---|---|
|Gdzie przerwałem?|location i furthest to różne wartości|Wznów z kursora, pokaż najdalszy postęp osobno.|
|Czy przeczytałem?|readingCompleted uwzględnia też finished|Etykieta „Lektura zakończona”. Nie wyciągać wniosku o zrozumieniu.|
|Czy rozumiem?|attempts to wyniki prób danej wersji|Pokaż ostatni i najlepszy wynik z mianownikiem. Brak próby to „Nie sprawdzono”.|
|Czy użyłem?|practiced, practiceDate, wpis w DayBook|Pokaż osobno „W planie” i „Wykonano”. Opcjonalnie zapytaj o rezultat.|
|Czy zakończyłem kurs?|finished ustawiane przyciskiem|Zachować ręczne potwierdzenie i możliwość późniejszego quizu.|

**P2.** [Lesson.swift, wiersze 220–244](../../iOS/App/Lesson.swift#L220) pozwala zakończyć kurs bez quizu i praktyki. [Journal.eligible](../../iOS/App/Learning.swift#L120) usuwa już przeczytane materiały z tej puli rekomendacji. Znika okazja do przypomnienia w tym miejscu. Dodać oddzielną sekcję „Do przećwiczenia” opartą na stanie praktyki. Nie wstawiać ponownie przeczytanej lekcji do propozycji lektury.

## Propozycja przebiegu

Karta kursu zawiera cel, czas lektury i oddzielny czas praktyki, rozdziały, źródła oraz jeden przycisk. Nowy użytkownik widzi „Zacznij”, powracający „Wznów” z nazwą rozdziału, po lekturze „Sprawdź się”, po próbie „Zaplanuj praktykę”. Przy istniejącym wpisie otworzyć datę tego wpisu. Przy ukończeniu pozostawić dostęp do spisu i historii.

Pilotaż sales3. W rozdziale drugim użytkownik wybiera parafrazę, widzi konsekwencję i możliwość powrotu do fragmentu. W quizie sprawdza się na innym przykładzie. Następnie dodaje „Popraw parafrazę” na 6 minut, otwiera plan i potwierdza wykonanie. Pytanie po zadaniu „Co zmieniłeś po sprostowaniu?” pozostaje opcjonalne. Zapisywać wyłącznie własną refleksję bez danych klienta.

**Eksperyment z powtórkami.** Po zgodzie jedna krótka próba przypomnienia bez podpowiedzi po 1, 3 i 7 dniach. To robocze odstępy. Po błędzie pokazać uzasadnienie i zaproponować jutro, po pominięciu pozwolić wybrać dzień. Maksymalnie jedna propozycja dziennie, bez zaległego stosu. Wymaga trwałego ID pytania, wersji i osobnej historii odpowiedzi. Dawne sumy punktów nie wystarczą. Oceniać odsetek poprawnych odpowiedzi na nowym przykładzie i udział ukończonych praktyk w zaplanowanych dla tej samej wersji i okresu. Przy zerowym mianowniku pokazać brak danych.

Warunek odbioru obejmuje osobne próby po lekturze, bez quizu, po błędzie, po cofnięciu praktyki i po zmianie wersji. Brak sieci nie blokuje żadnej z nich. Zobacz [czytnik](14-READER.md) i [reguły migracji](26-DATA-ARCHITECTURE.md).

## Zmiana wynikająca z bieżącego testu

Na 31-Wynik.png w [sesji natywnej](02-RUNTIME.md) jednocześnie występują „Kurs ukończony”, wynik 0/3 i praktyka oczekująca. [ending](../../iOS/App/Lesson.swift#L230) ustawia osobną datę zakończenia po dotknięciu. **P2** słowo „ukończony” może sugerować sprawdzoną umiejętność. Nie wycofuj już przyznanego postępu. Doprecyzuj, że licznik 1/10 dotyczy zakończonych materiałów. Brak podejścia do quizu ma osobny stan od 0/3.

[Interaktywny wariant podsumowania](outcome.html) • [zrzut](outcome.png). Wykonaj trzy poprawne odpowiedzi, powtórz z gorszym wynikiem i otwórz praktykę. Najlepszy wynik pozostaje, ostatni wynik się zmienia. Cofnięcie praktyki zachowuje stan lektury. Wariant nie zmienia produkcji i utrzymuje próbę wyłącznie w bieżącym widoku. W iOS przy migracji istniejące ukończenie znaczy „Materiał zakończony” bez automatycznego oznaczania wszystkich bloków jako przeczytanych.
