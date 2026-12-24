# Postęp w Atlasie

Wskaźnik na mapie to liczba ukończonych kursów podzielona przez liczbę różnych powiązanych kursów. Przeczytany kurs bez finished pozostaje w liczniku lektur. Zadania praktyczne i misje mają własne liczniki. Kompetencja bez kursów pokazuje dostępne misje lub informację o mapie wiedzy.

- Wiedza korzysta z Record.readingCompleted, finished, chapters i attempts. Widoczna jest liczba prób i najlepszy wynik względem liczby pytań w danej lekcji.
- Praktyka korzysta z practiced, ukończonych kroków programu w ProgressData.done i zakończonych własnych zadań z skillID. Zadanie ćwiczeniowe z kursu nie wchodzi ponownie do licznika własnej praktyki.
- Doświadczenie ma zarezerwowaną listę identyfikatorów. Dziennika doświadczeń w tej wersji nie ma.

Ostatnia aktywność jest najpóźniejszą dostępną datą z historii zapisanej przez kursy, planer i misje. Starsze quizy bez daty nie otrzymują sztucznej daty. Zalecenia korzystają z Journal.rank. Pozycje bez powiązania z Academy mogą nadal mieć dostępne misje lub własną praktykę. Liczniki dotyczą powiązanych materiałów. Ten sam kurs może występować przy wielu kompetencjach, wewnątrz podsumowania dziedziny jest liczony raz.

Dodawanie otwiera TaskEditor z datą, porą i priorytetem w dodatkowych opcjach. Kursy zachowują klucze learn-read-, learn-quiz- lub learn-finish-, ćwiczenia klucze practice-. Istniejący wpis można przeplanować. Własne zadanie przechowuje opcjonalne skillID. Stare wpisy bez tej wartości są nadal dekodowane. Atlas nie zapisuje XP ani kopii statystyk. Stary format ProgressData, grupa kluczy i model WidgetKit pozostają bez zmian.
