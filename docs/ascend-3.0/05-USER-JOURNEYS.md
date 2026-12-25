# Osiem scenariuszy

Otwórz [pracownię](studio.html), wybierz scenariusz po lewej. Przycisk dołu wykonuje następny krok. „Wstecz” wraca do poprzedniego, „Zamknij” zapisuje lokalnie bieżący scenariusz i wybory, „Wznów” odtwarza ostatni zamknięty widok. Wybór nowej ścieżki rozpoczyna ją od początku. Zapis dotyczy syntetycznej demonstracji jednego użytkownika w tym samym profilu Chrome. Dla prowadzącego próbę poniżej podano kryteria przyszłego wdrożenia.

|Scenariusz i cel|Ważny moment|Co ma przetrwać przerwę|Kiedy uznać za gotowe|
|---|---|---|---|
|1. Pierwszy start • 6 ekranów|Cel → kontekst → czas → zgoda na plan|Zatwierdzone wybory bez powtórnego onboardingu|Można pominąć i zmienić później, plan nie powstaje dwukrotnie|
|2. Plan • 6|Jedna rozmowa → wykonanie → wynik → refleksja|Stan próby i przypisana data|Cofnięcie poprawia licznik właściwego dnia|
|3. Nauka • 7|Materiał → kurs → fragment → decyzja → quiz → praktyka → dzień|Blok, odpowiedź, historia prób|Zła odpowiedź wyjaśnia problem, ponowienie dodania otwiera tę samą praktykę|
|4. Mapa • 7|Kariera → polecane słuchanie przez relację tematyczną → szczegóły → kurs → próba → powrót|Wybrany węzeł, skala, filtr, środek|Ta sama kompetencja po powrocie. Rodzic listen to conversation w Relacjach. [Sprawdź strukturę](atlas.html).|
|5. Wygląd • 7|Włosy → technika → rutyna → produkt → lista → przegląd w planie|Wpis listy i używane akcesoria|Zakup opcjonalny, brak ceny nie oznacza zera|
|6. Zdrowie • 6|Badania → edukacja → źródła → pytania → zapis|Prywatny materiał bez danych w skrótach|Brak nagrody lub wniosku terapeutycznego|
|7. Kalendarz • 6|Dzień → dodaj → zmień godzinę → zaznacz → podsumuj|Wybrany dzień i edytowane wystąpienie|Dzień sąsiedni bez zmian, anulowanie nie zmienia czasu|
|8. Widżet • 4|Podgląd → praktyka → potwierdzenie → nowy widok|ID misji i potwierdzony stan|Brak fałszywej obietnicy natychmiastowego odświeżenia|

[Definicje kroków](flows.js) i [test](verify.cjs) służą do powtórzenia drogi głównej. Wiersze informacyjne, część skrótów i kontrolki w ilustracjach są statyczne. Odpowiedzi zmieniają przebieg testowego quizu. Scenariusze nie współdzielą produkcyjnego modelu. Po zakończeniu wracają do startowego dnia. Zakładka w czytniku to lokalna zmiana etykiety, bez trwałości. Widżet symuluje uaktualnioną oś czasu. [Oddzielny Atlas](atlas.html) ma historię wewnątrz strony, wyszukiwarkę i wariant listowy, bez fizyki gestów. Próbę gestów prowadź w SwiftUI.
