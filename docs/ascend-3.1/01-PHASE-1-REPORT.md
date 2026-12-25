# Ascend 3.1 • Phase 1

Baza `main` przy `6ccbdbe7533a67a72c2c353903a4ae55b14c9bcc`. Zakres obejmuje zadania 03, 04, 05, 06 i 08. Bez zmian pliku projektu, wersji aplikacji, identyfikatorów, formatu zapisu, uprawnień, materiałów lekcji ani zależności.

## Co się zmieniło

| Zadanie | Diagnoza i zmiana | Pliki względem iOS |
|---|---|---|
| 03 | Bieżący encoder nie wystarcza do kontroli wstecznej zgodności. Dodano stałe wejścia, testy semantyczne, testy w osobnych procesach i kontrolowane błędy | Tests/Phase1.swift, Tests/check-phase1.sh |
| 04 | data(forKey:) nie odróżnia złego typu od braku. didSet publikował zmianę przed kodowaniem, a try? ukrywało błąd. Academy weryfikuje wartość, koduje kandydata i publikuje dopiero po przyjęciu danych | App/Learning.swift |
| 04 | Zapis, nawigacja i działania po zmianie miały osobne ścieżki. Wynik zapisu warunkuje zamknięcie edytora, wynik quizu i skutki uboczne. Ostrzeżenie, ponowienie i ochrona tekstu | App/DayEditor.swift, App/DayExtras.swift, App/Lesson.swift, App/Courses.swift, App/Today.swift, App/Ascend.swift |
| 05 | Powtórne tworzenie wpisu z szablonu mogło podmienić notatkę. Różne klucze mogły wskazywać tę samą praktykę lub krok. Zachowano oryginalny wpis, deduplikację w widoku oraz jawne ustawianie wykonania | App/Planner.swift, App/Learning.swift, Shared/Plan.swift |
| 06 | Kolizja destination dla Int, brak tras ćwiczeń i kursów oraz brak synchronizacji arkuszy. Osobne cele i kolejka długości jeden. Health korzysta z tego samego cyklu zamknięcia arkusza | App/Ascend.swift, App/Planner.swift, App/Today.swift, App/Courses.swift, App/SkillAtlas.swift, App/SkillDetail.swift, App/Health.swift |
| 06 | Test przewija kontrolki nad paskiem kart, sprawdza rzeczywiste cofnięcie, drzewo, śledzenie, położenie węzła, linki oraz szkice | UITests/AscendFlow.swift |
| 08 | Pusta lista misji była interpretowana jako gotowy dzień. Opis celu nie odpowiadał adresowi. Odrzucony intent mógł zwrócić sukces. Dodano wspólne rozróżnienie stanów, adresów i odmowy działania | Shared/Plan.swift, Shared/Action.swift, Shared/Dashboard.swift, Widgets/Widgets.swift, App/Ascend.swift |

## Kolejność dalszych prac

07 wymaga decyzji 01 i odbioru 06. 09 zależy od 05 i 07. 10, 11 i 13 zależą od 09, a 12 od 11. Do 14 potrzebne są 08, 10 i 12. Żadne z tych zadań nie było wdrażane w Phase 1.

[Ochrona zapisów](02-DATA-INTEGRITY.md) · [Nawigacja](03-NAVIGATION-CONTRACT.md) · [Weryfikacja i ryzyka](04-REGRESSION-RESULTS.md)
