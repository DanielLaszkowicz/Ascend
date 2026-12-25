# Obecna aplikacja • audyt ścieżek

Punkt odniesienia to lokalne v2.2.1. Wiersze poniżej opisują **odczyt implementacji**, a nie pomiar zachowania użytkownika. Źródła względem [iOS/App](../../iOS/App). Każdy numer wskazuje początek definicji lub konkretną instrukcję. Stany w ostatniej kolumnie są propozycją kontroli lub zmian. Tam, gdzie brak dowodu na trudność lub zbędny krok, pozostaje ona nieustalona. Priorytety dotyczą skutku dla korzystania. P2 utrudnia zadanie, P3 dotyczy dopracowania. P4 to propozycja rozwoju.

## Dzisiaj

|Wejście i źródło|Cel, hierarchia i akcja → wyjście|Obserwacja lub ryzyko → decyzja|
|---|---|---|
|Start albo karta Dzisiaj • Today.swift:135, 277|Powitanie, tydzień, priorytet, plan, kontynuacja, inspiracja, refleksja → wykonaj albo otwórz powiązany materiał|Zachować działający plan na dziś i inny dzień. P2 menu dnia miesza opcje dnia i zmianę tygodnia, co utrudnia odkrycie kalendarza → pokazać strzałki obok tygodnia. Dla każdej zmiany tygodnia przez menu można usunąć 1 otwarcie.|
|Pasek tygodnia • Today:7|Dzień, licznik, wybór → zmiana zawartości w miejscu|P2 ograniczenie skali pisma. Test powrotu do dziś i przejścia przez północ.|
|Priorytet • Today:47|Cel, skrót notatki, akcja, menu → zadanie, lekcja lub przełożenie|P3 skrót do pierwszej kropki i 90 znaków może zgubić warunek → odrębne krótkie pole redakcyjne. Zachować „Dlaczego ten wybór?”.|
|Plan • Today:105,304|Grupy i wiersze → zalicz, cofnij, otwórz edytor, odkryj pozostałe|Zachować dwa cele dotykowe i cofnięcie. P2 przy trybie lekkim testować różnicę między „wszystkie widoczne” a „cały dzień”.|
|Plus lub wiersz • DayEditor.swift:51|Nazwa, data, powiązanie, czas i reguły → zapisz, anuluj, pomiń, usuń|P2 edycja misji rozdziela plan i widżet (121) → pokazać datę w obu kontekstach. Sprawdzić pustą nazwę, powiadomienia bez zgody i przeniesienie zajętego terminu.|
|Edycja kursu lub cyklu • DayEditor:187,197|Kurs lub dni tygodnia → przywróć wybór w formularzu|Zachować opcję „Brak”. P2 testować ostatni odznaczony dzień i wpływ zakończenia serii na archiwum.|
|Menu dnia • DayExtras.swift:3,54|Tryb, praca lub wolne, odnośniki → zamknij, harmonogram albo cele|P3 zmiany wiązane od razu z modelem → dodać jawny komunikat o automatycznym zapisie.|
|Minutnik • DayExtras:78|Budżet 5–60, propozycje, pusty wynik → czytnik lub edycja|P2 sama zmiana budżetu zapisuje wybór, choć pytanie dotyczy „teraz” → wyjaśnić czas obowiązywania i dodać reset.|
|Priorytet i zaległości • DayExtras:3–52,101|Lista → wybór zadania albo edytor zaległości → powrót|Zachować doładowanie starszych dni. P3 rozróżnić wynik zerowy i koniec przeszukiwania.|
|Profil lub menu • DayExtras:117|Imię, dni pracy, godziny → wróć, przelicz alerty|P2 sprawdzić zmianę godzin po zaplanowaniu i brak zgody. Zachować przywracanie domyślnych godzin.|
|Podsumowanie • DayExtras:162|Refleksja, zapis, kurs i plan jutra → edytor lub zamknięcie|P2 test pozostawienia niezapisanej notatki przy geście w dół. Zachować przejście od wniosku do działania.|

## Odkrywanie i nauka

|Wejście i źródło|Cel, hierarchia i akcja → wyjście|Obserwacja lub ryzyko → decyzja|
|---|---|---|
|Odkrywaj • Courses.swift:159|Kategorie, kontynuacja, polecane, ścieżki, pozostałe i powtórki → kurs lub ścieżka|Zachować kontynuację. P2 ukrycie ostatniej propozycji przy niepustej liście nie uruchamia komunikatu o braku kursów → zaoferować cofnięcie preferencji na miejscu.|
|Ścieżka • Courses:120|Bieżący kurs, lista → rozpocznij, wznów lub wybierz inny|P3 odróżnić ukończenie czytania, quizu i praktyki przy powrocie. Karta prowadzi do czytnika, nie zakładamy osobnej strony szczegółów.|
|Lupa lub zakładki • Courses:226|Zapytanie, kursy, odnośnik do artykułów → czytnik albo druga biblioteka|P2 przejście do artykułów wymaga 1 dodatkowego otwarcia → wspólne wyniki z oznaczeniem typu. Zachować zapytanie.|
|Inspiracje • Courses:246 i Ascend.swift:292|Krótkie lekcje lub biblioteka z filtrami → wybór artykułu|P3 po zamknięciu sprawdzić stan zaznaczenia i przewinięcie, zwłaszcza gdy zapisany element usunięto z listy.|
|Artykuł • Ascend:228|Nagłówek i treść → zamknij|P4 po lekturze zaoferować jedną powiązaną praktykę. Zachować lżejszą formę od kursu.|
|Czytnik • Lesson.swift:40–203|Ładowanie, wstęp, rozdziały i bloki → spis, podsumowanie, wstecz|P2 po błędzie odczytu jest informacja bez ponowienia → udostępnić powrót do katalogu i próbę bez utraty pozycji. Zachować zapis bloku i ułamka.|
|Spis i koniec • Lesson:172–241|Nawigacja po rozdziałach, restart z potwierdzeniem, przeczytanie → praktyka lub dalej|P2 sprawdzić przeskok do końca bez odwiedzenia rozdziałów. Rozdzielić deklarację od rzeczywistej historii ćwiczeń.|
|Praktyka • Lesson:263|Opis → dodaj do Dzisiaj, edytor, stan zaplanowany|Zachować stan po zapisie. P2 przetestować powrót po usunięciu zadania i zmianę daty.|
|Quiz • Lesson:293|Wybór, sprawdzenie, feedback, powrót do rozdziału, wynik → powtórz lub ukończ|P2 zweryfikować ponowne wejście po zaznaczeniu i po zaakceptowaniu odpowiedzi. Zachować powrót do kontekstu.|
|Profil albo warstwy • Courses:257|Nauka, opcjonalne preferencje, zapisane i postęp → czytnik albo ścieżka|P2 reset wszystkich ocen ma szeroki skutek → przy ukrytym materiale zaoferować lokalne cofnięcie pojedynczej oceny.|

## Atlas, zdrowie i profil

|Wejście i źródło|Cel, hierarchia i akcja → wyjście|Obserwacja lub ryzyko → decyzja|
|---|---|---|
|Ascend • SkillAtlas.swift:114, SkillMap.swift|Mapa, dziedzina, gałąź, kompetencja, panel → wybór, pan, pinch, centrowanie, szczegóły|Zachować kamerę i listę alternatywną. P2 przetestować zmianę widocznych węzłów z fokusowanym elementem VoiceOver i po powrocie z kursu.|
|Lupa albo lista • SkillDetail.swift:3|Hierarchia, zapytanie → wybór kompetencji|P3 przy powtarzających się tytułach wymagać ścieżki rodzica, przy pustym wyniku resetu.|
|Warstwy • SkillDetail:54|Widoczność, reset, lista, tematy i postęp → powrót lub kolejny poziom|P2 menu łączy filtry i niezależne przejścia → wydzielić sekcję „Przeglądaj”. Zachować reset.|
|Panel kompetencji • SkillDetail:126|Opis, nauka, kursy i praktyka → czytnik, edytor lub mapa|P2 sprawdzić węzeł bez kursu i bez postępu. Zachować własną praktykę i powrót na mapę.|
|Wszystkie tematy • Ascend:404,465|Drzewo rozwoju → temat, śledzenie misji, zasoby → czytnik lub wstecz|P2 wtórna hierarchia obok mapy → nazwać relację między misją i kompetencją, nie usuwać identyfikatorów.|
|Zdrowie • Health.swift:16|Kategorie badań, suplementów i leków, wyszukiwanie, karta lub kurs → szczegóły|P2 informacja o dacie cen jest na dole listy (68) → datować cenę przy kwocie i odróżnić brak aktualizacji. Bez oceny medycznej.|
|Pozycja zdrowotna • Health:77|Opis, ryzyko, pytanie, źródła → zapisz na wizytę, usuń lub zamknij|Zachować przygotowanie pytania. P2 przy źródle odróżnić stan przeglądu eksperckiego i dostępność offline.|
|Profil • Ascend:534|Imię, XP, aktywność, harmonogram, preferencje, widżety → przejście lub powrót|P2 odnośnik „Nauka i preferencje” jest pod tytułem „Widżety” → przenieść przed tytuł. Zachować podsumowanie.|
|Podgląd widżetów • Ascend:591|Prezentacja form → wstecz|P2 oddzielić wizualny podgląd od działania na ekranie systemowym. Zmiana planera nie gwarantuje zmiany kroku programu.|

Nie stwierdzono odrębnych kart onboardingu, sklepu, mentora ani oddzielnego modułu społecznościowego w Root (Ascend:54). Awaria historii ma ostrzeżenie o wstrzymaniu zapisu. P2 dodać dostępną pomoc w odzyskiwaniu bez nadpisywania danych. Nie traktować galerii deweloperskiej ilustracji ani podglądów DEBUG jako dodatkowych funkcji docelowych.

## Odniesienie wizualne z repozytorium

[10 kadrów Atlas221](../../iOS/docs/Atlas221) ma rozmiar 1320 × 2868. To materiał historyczny. Na [przeglądzie](../../iOS/docs/Atlas221/01_atlas_overview.png) pięć dziedzin odróżnia ilustracja i podpis, na [zbliżeniu](../../iOS/docs/Atlas221/07_atlas_focus.png) pomarańczowa linia i narożniki wspierają rozpoznanie wyboru. Zachować stopniowe odsłanianie treści. Na [poziomie Kariera](../../iOS/docs/Atlas221/04_atlas_career.png) grupa „Sprzedaż” zawiera rząd samych symboli. P2 hipoteza o trudnościach rozpoznania kompetencji. Próba porównawcza polega na odnalezieniu „Obiekcji cenowych” bez wyszukiwarki i bez podpowiedzi osoby prowadzącej. W wariancie testowym po wyborze gałęzi pokazać nazwy kompetencji w dolnej liście i zmierzyć liczbę błędnych wyborów. Nie poszerzać wszystkich etykiet równocześnie.

## Macierz odbioru dla przyszłych zmian

Każda komórka to warunek odbioru, bez domyślnego statusu zaliczenia. Dowody z prób znajdują się w [osobnym rejestrze](02-RUNTIME.md).

|Obszar|Podstawowy|Pusty|Długi / AX5|Rozpoczęty|Ukończony|
|---|---|---|---|---|---|
|Plan|Widać co zrobić i kiedy|Można dodać bez celu|Cały tytuł w edytorze|Zmiana daty nie duplikuje|Cofnij przywraca liczniki|
|Rutyna|Termin i cykl są jawne|Brak dni blokuje zapis cyklu|Wszystkie dni osiągalne|Pomiń tylko wybraną datę|Zakończenie nie kasuje historii|
|Refleksja|Widoczne podsumowanie i pytania|Można zamknąć bez wpisu|Pole rośnie nad klawiaturą|Przejście do lekcji nie gubi szkicu|Zapisany wpis wraca po restarcie|
|Odkrywaj|Jedna pierwsza rekomendacja|Reset filtrów i ocen|Elastyczny układ karty|Kontynuacja we właściwym rozdziale|Lekcja w powtórkach|
|Czytnik|Cel, czas i pierwszy blok|Błąd odczytu bez zmiany historii|Zmiana tekstu zachowuje blok|Powrót ze spisu do pozycji|Otwórz ponownie bez nowej nagrody|
|Quiz|Jedna decyzja na ekranie|Brak pytań nie blokuje wyjścia|Każdy wariant czytelny|Ponowne wejście zachowuje zatwierdzoną próbę|Powtórka nie zaciera historii|
|Atlas|Pięć dziedzin|Lista alternatywna po filtrze|Pełne nazwy dostępne w liście|Powrót z kursu zachowuje kamerę|Stan widoczny też bez koloru|
|Zdrowie|Ryzyko przed zapisem|Czytelny brak wyników|Pełny opis bez limitu linii|Zapisane pytanie można wycofać|Powrót nie duplikuje pytania|
|Profil|Poziom i aktywność|Neutralny monogram|Imię zawija się bez obcięcia akcji|Zmiana harmonogramu aktualizuje alerty|Ukończenie nie podwaja XP|
|Widżet|Jasny cel i termin|Wejście do planowania|Najważniejszy czas nie znika|Link otwiera tę samą misję|Po zmianie stanu czytelny czas danych|

## Potwierdzony przypadek ukończenia przy wyniku 0/3

W świeżej sesji testEditorial odtworzono kurs „Jak klient wybiera?”, dodano ćwiczenie do Dzisiaj, trzykrotnie wybrano pierwszą odpowiedź i użyto „Ukończ kurs”. Na 31-Wynik.png obok wyniku 0/3 oraz niewykonanej praktyki widnieje „Kurs ukończony” i postęp ścieżki 1/10. 32-Dalej.png potwierdza przejście do następnego kursu. 33-Zapisane.png pokazuje status „Ukończono” w zakładkach. [Lesson.swift:230–241](../../iOS/App/Lesson.swift#L230) ustawia datę końca na żądanie użytkownika.

**P2 • semantyka osiągnięcia.** Obecna etykieta nie pozwala w zakładkach odróżnić ukończenia materiału od opanowania umiejętności. Nie ma dowodu na utratę danych ani na błąd względem ustalonej reguły aplikacji. Proponujemy zachować możliwość przejścia dalej oraz historię. W zakładkach i Atlasie rozdzielić „Materiał zakończony”, „Quiz 0/3 • spróbuj ponownie” i „Praktyka zaplanowana”. Dla tej kombinacji następna rekomendacja powinna wskazać powtórkę błędnej decyzji. Test akceptacyjny obejmuje 0/3 bez wykonania, 3/3 bez wykonania, wykonanie, cofnięcie oraz odtworzenie starego zapisu bez wyniku.

## Dwa takie same wiersze po przeniesieniu

P2 • potwierdzono w testRoutineDay, obraz 39-Przelozenie.png. W trybie Morning przenieś rozgrzewkę z piątku na sobotę, uruchom ponownie i otwórz sobotę. Oba wiersze pokazują „Rozgrzewka sprzedażowa”, Kariera, 5 min, Rutyna. Stan jest zgodny z [testem dwóch ID](../../iOS/UITests/AscendFlow.swift#L252). Użytkownik nie widzi, który wpis jest przesunięty i który powinien cofnąć. Przy wierszu przeniesionym pokazać „Z piątku” wraz z odpowiednią wartością VoiceOver, w edytorze uprzedzić o drugim wystąpieniu. Zachować dwa odrębne zapisy. Sprawdzić, czy wykonanie lub cofnięcie każdego z nich zmienia tylko wskazany identyfikator.
