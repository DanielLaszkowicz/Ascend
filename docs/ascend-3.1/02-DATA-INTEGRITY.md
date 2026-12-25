# Ochrona danych i umowa tożsamości

Academy jest jedynym właścicielem Journal pod `ascend.learning.v1`. DayBook jest jego częścią. Kandydat powstaje przez kopiowanie wartości, również przy zapisie przez Binding. Academy przed kodowaniem sprawdza poprzedni obiekt. Publikuje kandydata po zleceniu zapisu i sprawdzeniu widoczności wartości w pamięci UserDefaults. To wykrywa m.in. odmowę i podmianę poprzedniej wartości. Nie daje transakcji między procesami ani gwarancji fizycznego zapisu na nośniku.

Brak klucza pozwala zacząć. Inny typ, puste bajty lub błąd dekodowania blokują mutacje i migrację. Ponowienie czyta ten sam klucz. Błąd kodowania lub zapisu pozostawia zatwierdzony stan, można powtórzyć operację. Nie wykonujemy resetu. Niezapisane odpowiedzi ćwiczeń żyją w pamięci procesu. Odczyt materiału, niezależne misje i zakładki pozostają dostępne. Nie zmieniano identyfikatorów, formatu JSON ani właścicieli ustawień, zakładek i pytań zdrowotnych.

| Rodzaj | Tożsamość w planie | Właściciel wykonania |
|---|---|---|
| Misja | ID kroku w obrębie dnia. Zamrożona agenda i wyjątek planera mogą wskazywać ten sam krok | Player i ProgressData.done w Keychain, 10 XP za unikatowy krok |
| Praktyka | practice- plus ID kursu, jeden termin w DayBook | Record.practiced i practiceDate |
| Etap kursu | learn- plus rodzaj i ID kursu | Record, według wcześniejszych zasad ukończenia |
| Własne zadanie | Własny identyfikator. Powiązanie z kursem nie czyni z niego ćwiczenia | DayItem.completed |
| Rutyna | ID serii i oryginalny dzień po znaku @ | Wyjątek wpisany pod dotychczasowym ID |

Termin day może się zmienić niezależnie od daty wykonania. Przeniesienie wtorkowego wystąpienia na środę może dać dwie pozycje w środę. Obie mają inne ID. Tytuł i opcjonalne skillID nie są kluczami. Przy aliasie ćwiczenia projekcja daje pierwszeństwo kanonicznemu rekordowi. Nie kasuje historycznych wpisów. Daty kalendarzowe zmieniają się o dzień w lokalnym kalendarzu. Harmonogram nocny dotyczy pory i powitania.

## Próby syntetyczne

Stałe JSON oraz asercje w [Phase1.swift](../../iOS/Tests/Phase1.swift) znajdują się poza bundlem. Testy uruchamia się z katalogu repo przez `TZ=Europe/Warsaw bash iOS/Tests/check-phase1.sh`.

| Przypadek | Operacja i oczekiwanie po odczycie |
|---|---|
| 01 | Nowa domena bez klucza ma pustą historię i plan |
| 02 | Zmiana odpowiedzi zachowuje blok, 40% lektury i nieukończony sales3 |
| 03 | Zapis innego rekordu zachowuje ukończenie sales1, próby i praktykę |
| 04 | W zamrożonym planie krok, własny wpis i rutyna liczone niezależnie |
| 05 | Wpis bez skillID pozostaje czytelny |
| 06 | Dwukrotne zaplanowanie i przeniesienie w obie strony zachowuje notatkę i jedno wystąpienie |
| 07 | Ustawienie, ponowienie, cofnięcie i wykonanie daje 10 XP za krok. Praktyka nie nalicza XP |
| 08 | Uszkodzone bajty i nieprawidłowy typ pozostają bez zmian po próbach zapisu |
| 09 | Nieznane odniesienia pozostają w archiwum. Brak celu nie tworzy wpisu |
| 10 | Niedostępny odczyt, odmowa zapisu, błąd kodowania i nieaktualna kopia są odrzucane |

## Granice odczytu i zapisu

Typ treści określają mission, exercise, courseStep i series. ID zadania wskazuje wpis, kurs wskazuje materiał w katalogu, a skillID jest opcjonalnym powiązaniem z Atlasem. Dla wystąpienia rutyny niezmienny jest pierwotny dzień. W teście 04 plan po przeniesieniu zawiera jednocześnie cztery rodzaje wpisów, w tym dwie ukończone pozycje. Powtórzenie ustawienia wykonania zachowuje datę. Celowe przełączenie może je cofnąć.

Dla przypadków 02, 03, 05, 06 i 09 test po ponownym odczycie sprawdza m.in. odpowiedzi, pozycję tekstu, daty, próby i powiązania. Dodatkowy cykl czterech procesów zapisuje zmianę profilu, sprawdza pozostałe pola, podstawia ucięty JSON i próbuje go zmienić. Ostatni proces porównuje dane bajt po bajcie. Test używa osobnej domeny, usuwa tylko własne dane syntetyczne. Test UI złego typu używa nadpisania argumentem startowym. Nie zastępuje testu bajtów.

Player korzysta z istniejącego wspólnego Keychain. W kompilacji DEBUG dla symulatora z ASCEND_TEST_SESSION konto otrzymuje sufiks testowy. Journal i kamera używają kluczy sesji. Zwykłe uruchomienie rozszerzenia nie dziedziczy zmiennych procesu testowego. Próby UI nie dowodzą współdzielenia danych między procesami widżetu i aplikacji.

Po konflikcie rewizji Disk powtarza pełny odczyt, mutację i zapis warunkowy, maksymalnie cztery próby. Test wstrzykuje równoczesną zmianę drugiego kroku, sprawdza wynik 20 XP, a następnie cztery konflikty i błąd. Sprawdza produkcyjną pętlę ponawiania. Nie wymusza fizycznego konfliktu dwóch klientów SecItem.

MissionSummary uwzględnia wyłącznie misje w ProgressData oraz Atlas. Pusta agenda z samym ćwiczeniem lub rutyną nie oznacza ukończonego dnia. Nieznany krok w agendzie lub błąd odczytu uniemożliwia oznaczenie sukcesu. Prostokąt na ekranie blokady wybiera temat pierwszego zaległego kroku. Cel prowadzi do tematu po uwzględnieniu wymagań. Przy braku celu, dla poziomu i zwykłego zestawienia dnia używany jest adres Dzisiaj. Nazwy i treści kroków zachowują privacySensitive. Akcja sprawdza dzień i obecność kroku wewnątrz każdej próby. Błąd przerywa operację przed utrwaleniem nowej agendy i powoduje żądanie odświeżenia WidgetKit.
