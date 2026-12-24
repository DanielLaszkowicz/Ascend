# Rutyny

DayBook.routines przechowuje definicje z datą początkową włącznie i opcjonalną datą końcową wyłącznie. Wystąpienie ma identyfikator złożony z ID reguły i pierwotnego lokalnego dnia. Wygenerowane wystąpienia nie wymagają wpisów w pamięci trwałej do pierwszej indywidualnej zmiany.

Można wybrać każdy dzień, konkretne dni tygodnia, N dni tygodniowo rozłożonych od dnia startu, odstęp N dni kalendarzowych albo dni pracy i wolne. Plan tygodnia definiuje użytkownik, a dla wyjątku wystarczy zmienić rodzaj konkretnego dnia. Reguła oparta na dniach pracy przelicza się zgodnie z bieżącym harmonogramem. Zapisane wyjątki i wykonania pozostają w historii.

- Zmiana jednego dnia zapisuje wyjątek pod pierwotnym identyfikatorem. Po przeniesieniu na dzień innego wystąpienia widoczne będą dwa różne terminy.
- Zmiana od tego dnia zamyka regułę, otwiera nową i przenosi wyjątki przypadające na dalsze terminy.
- Zmiana całej rutyny zastępuje parametry reguły. Zachowuje zapisane osobno wystąpienia.
- Pominięcie dotyczy jednej daty. Zakończenie rutyny pozostawia dotychczasowe wykonania.

Przed dodaniem synchronizacji warto wdrożyć wersje harmonogramów, aby odtwarzać historyczne plany pracy również dla terminów, których użytkownik nigdy nie edytował.
