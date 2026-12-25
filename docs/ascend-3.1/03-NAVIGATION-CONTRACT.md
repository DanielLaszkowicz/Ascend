# Nawigacja Phase 1

## Właściciele stosów

Tagi i kolejność pozostają bez zmian. Dzisiaj (0), Odkrywaj (3), Ascend (1), Zdrowie (4) i Profil (2) mają oddzielne stosy. Parser AppRoute nie wykonuje operacji. Po walidacji składni resolve sprawdza aktualny katalog, Atlas lub Journal. Player wykonuje przejście po pierwszym odczycie danych w Root. Wracając z tła, aplikacja ponownie odczytuje wspólny postęp.

| Adres | Zachowanie | Brak celu |
|---|---|---|
| `ascend://today` | Powrót do korzenia 0. TodayScreen zużywa żądanie przy aktywacji i oblicza lokalne dziś, również po przeglądaniu jutra | Nowy dzień bez tworzenia zadania |
| `ascend://topic/1` | Stos 1 i TopicRoute z dodatnim ID tematu. Identyczny cel nie dodaje ekranu | Dzisiaj i komunikat |
| `ascend://course/sales3` | Stos 3 i CourseReader z wznowieniem. Otwarty katalog zachowuje tryb zakładek oraz zapytanie. Linki wewnętrzne pozostają przy nadawcy | Biblioteka i komunikat |
| `ascend://practice/practice-sales3` | Stos 0, aktualny dzień wpisu i edytor. Parametr to pełny klucz DayBook.entries, równy ID wpisu i prefiksowi practice- z ID kursu. Data nie wchodzi do ID | Dzisiaj i komunikat dla braku, pominięcia, złej daty oraz obcego wpisu |

Limit adresu wynosi 512 bajtów. Jednokrotne dekodowanie ID dopuszcza do 128 bajtów liter ASCII, cyfr, łącznika i podkreślenia. Parametry, fragmenty, port, dane logowania i nadmiarowe segmenty są odrzucane. Obcy schemat jest ignorowany. Błędna składnia ascend pozostawia bieżący ekran. Wejście do kursu nadal może zaktualizować historię otwarcia. Sam parser nie zmienia historii ani XP.

## Drzewo i arkusze

W bazie zarówno korzeń mapy, jak i Warstwy rejestrowały destination dla Int. Na symulatorze po star-1 pozostawało drzewo, a SwiftUI zgłaszało konkurencyjną rejestrację. Obserwator ścieżki mapy mógł dodatkowo zamykać arkusz. Szczegóły tematu z drzewa są teraz zwykłym celem NavigationLink w tym samym stosie arkusza. Kolejne cofnięcia odsłaniają drzewo i Warstwy. Zamknięcie Warstw wraca na zachowaną mapę. Trasa zewnętrzna ma osobny typ w korzeniu. Nie zmieniono numerycznych ID w danych.

## Szkice

Jest jedno miejsce na ostatni poprawny składniowo adres. Sprawdzenie istnienia celu następuje po zakończeniu edycji, więc zmiana terminu jest widoczna. Powtórzenie adresu właśnie edytowanego ćwiczenia nie otwiera drugiej kopii. Arkusze bez formularzy zamykają się od góry. Kolejne przejście czeka na onDismiss. Nie ma opóźnienia czasowego.

Edytor zadania obejmuje też termin ćwiczenia i notatki. Zmodyfikowane zadanie oraz refleksja wymagają zapisu lub świadomego odrzucenia. Anulowanie decyzji zostawia treść. Harmonogram zachowuje niezapisane imię. Odpowiedź w lekcji nadal zapisuje się przy zmianie tekstu. Po błędzie pozostaje szkic w pamięci, z możliwością powtórzenia zapisu lub odrzucenia. Oczekujący link nie zastępuje otwartej lekcji z takim szkicem. Proces zakończony przez system może utracić niezapisany tekst. Nie dodano zapisu szkiców na dysku.
