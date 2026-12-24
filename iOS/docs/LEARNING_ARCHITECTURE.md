# Architektura nauki

Aplikacja SwiftUI działa lokalnie od iOS 17. Root przechowuje jedną instancję Academy obok Player. Player nadal odpowiada za plan i widżety. Moduł nauki nie zmienia XP, blokad ani kluczy współdzielonych z rozszerzeniem.

## Dane

- App/Learning.swift definiuje Catalog, Track, Course, Lesson, Chapter, Passage, Assignment, Checkpoint, ReadingSource oraz osobny Journal.
- App/Academy/index.json przechowuje uporządkowane ścieżki, metadane kursów, tytuły rozdziałów i identyfikatory krótkich lektur. Na razie jedna ścieżka odpowiada jednej kategorii. Kurs wskazuje ścieżkę, pozycję nadaje kolejność w indeksie. Kompetencje dziedziczy po ścieżce.
- App/Academy/<id>.json zawiera tekst, pytania z indeksami prawidłowych odpowiedzi, ćwiczenie, źródła i podsumowanie. Plik jest dekodowany przy otwieraniu. Dzisiaj odczytuje także zadania przypisanych kursów. App/Academy/links.json łączy starsze artykuły z kursami.
- App/Courses.swift składa katalog z LazyVStack, ścieżek, wyszukiwarki, historii i integracji Dzisiaj. Grafiki korzystają z pamięci podręcznej UIImage i zapasowo z EditorialStore.
- App/Lesson.swift obsługuje czytnik, ćwiczenia i quiz. Ciągły układ jednego otwartego kursu pozwala obliczyć położenie po zmianie wielkości tekstu.

## Trwałość i granice

Dziennik JSON trafia do UserDefaults pod kluczem ascend.learning.v1. Dane dotyczą jednego lokalnego profilu, bez konta, synchronizacji z WWW i eksportu do widżetu. Nie wpisuj do notatek danych klientów. Przy błędzie dekodowania aplikacja blokuje nadpisanie zapisu i pokazuje ostrzeżenie. Przed rozbudową do wielu użytkowników zaplanuj migrację do magazynu transakcyjnego i oddzielne klucze profili.

Postęp jest odległością od początku do podsumowania. Po 280 ms przerwy, wyjściu z ekranu lub dezaktywacji zapisujemy rozdział, blok i ułamek jego wysokości. Przy zmianie tekstu możliwy jest powrót do początku rozdziału. Widoczność początku i końca rozdziału jest wskaźnikiem czytania. Przyciskiem użytkownik sam potwierdza ukończenie. Wynik quizu i wykonanie ćwiczenia mają osobne pola. Postęp ścieżki to stosunek liczby ukończonych kursów do wszystkich w ścieżce. Najlepszy wynik należy do konkretnej wersji quizu.

Weryfikacja obejmuje Tests/check-learning.sh, Tests/check-art.sh, Tests/main.swift oraz testy interfejsu AscendFlow. Test interfejsu używa odrębnego klucza dziennika na symulatorze.
