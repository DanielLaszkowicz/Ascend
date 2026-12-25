# Wydajność • baza pomiaru

## Lokalny koszt zasobów

Faktyczny rozmiar plików w checkoutcie. Dla każdego katalogu zsumowano stat().st_size zwykłych plików rekurencyjnie w Pythonie, bez rozmiaru katalogów. Wynik nie odpowiada wielkości instalacji, wariantowi po przetworzeniu przez Xcode ani pamięci po dekodowaniu.

|iOS/App|Pliki|Bajty|Największy plik w bajtach|
|---|---:|---:|---:|
|Academy|67|10 308 483|442 711|
|Assets.xcassets|22|7 290 376|2 123 470|
|Editorial2A|149|18 976 995|282 406|

## Gdzie mierzyć przed zmianą

1. **Ilustracje.** Editorial.swift:9–30 stosuje NSCache z limitem kosztu 12 MiB, uwzględnia koszt wierszy i wariant 2×. Pierwsze otwarcie wywołuje natychmiastowe dekodowanie obrazu. P2 ryzyko opóźnienia pierwszego przewinięcia. Zmierzyć pierwszy i ponowny przebieg tej samej listy w Time Profiler. Wydzielić dekodowanie poza UI tylko jeśli ślad potwierdzi koszt.
2. **Czytnik.** Lesson.swift:91–130 odczytuje pozycje rozdziałów i bloków oraz aktualizuje zakładkę. Koszt jednej pełnej iteracji rośnie z liczbą bloków. P2 sprawdzić najdłuższy rozdział i pięć powrotów do zakładki w SwiftUI Instruments. Porównać liczbę przeliczeń i trafność przywrócenia przed ograniczeniem częstotliwości aktualizacji.
3. **Atlas.** SkillMap.swift:711–746 aktualizuje dostępność po geście i rejestruje DEBUG drawMS podczas interakcji. Czas rysowania nie uwzględnia całego potoku prezentacji. Zachować aktualny renderer i wspólny układ. Porównać te same sekwencje pinch i przesunięcia z tym samym filtrem i postępem. Zbierać medianę oraz p95 czasu rysowania osobno od opóźnień klatek.
4. **Dzisiaj.** Today.swift:153–168 wywołuje prepare oraz snapshot aktywnego dnia. Zmierzyć tydzień z wieloma seriami oraz pusty dzień. Liczyć aktualizacje przy wybudzeniu i zmianie dnia. Wydzielić kosztowną część dopiero po uzyskaniu profilu.
5. **Pamięć.** Powtórzyć cykl mapa → kurs → praktyka → zamknięcie dziesięć razy w jednym procesie. Porównać żywe obiekty po stabilizacji, referencje do widoków i cache. Sam wzrost RSS nie dowodzi wycieku.

Nie wykonano profilu Instruments na urządzeniu, pomiaru baterii ani śledzenia klatek GPU. Budowa Debug i symulator służą wyłącznie jako baza funkcjonalna i do pomiarów porównawczych w tych samych warunkach.

## Wielkość obrazów po rozwinięciu • model, nie pomiar RSS

Odczyt nagłówków PNG biblioteką Pillow 13.0.0 i obliczenie szerokość × wysokość × 4 przy założeniu RGBA8 bez wyrównania wierszy. Academy zawiera 35 obrazów (45 486 000 B), Assets.xcassets 12 obrazów (25 606 032 B), Editorial2A 148 obrazów (98 508 800 B). Największy pojedynczy modelowany bufor to sigils.png 1774 × 887 (6 294 152 B). Sumy obejmują różne warianty skali, których aplikacja nie musi mieć jednocześnie w pamięci. Przy 480 × 480 koszt obrazka to 921 600 B, więc w założonym budżecie 12 MiB mieści się orientacyjnie 13 takich obrazków. Limit NSCache nie jest gwarancją górnej granicy całego procesu.

Zachować rozdzielenie katalogów i lazy loading. Nie przechowywać wszystkich dekodowanych ilustracji w obiekcie głównym. Zająć się osobno atlasem symboli, jeśli powtarzalny ślad wykaże niepotrzebne ponowne dekodowanie lub cache bez zwalniania.

## Próbka kontrolna Dzisiaj

25.12.2026 o 13:11:03 CET, symulator iOS 27.3, stan Morning, aplikacja Debug uruchomiona o 13:09:50 podczas kończenia pierwszego rozruchu symulatora. Polecenie ps -p 48122 -o pid,pcpu,rss,comm dla ścieżki z dedykowanym UDID i końcówką Ascend.app/Ascend zwróciło 186 432 KiB RSS oraz 17,2% CPU. To jedna próbka hosta, pod obciążeniem równolegle startującego runnera. Nie wyznacza stabilnego kosztu Dzisiaj, maksimum pamięci, czasu startu ani wycieku.

## Zarejestrowany ślad Atlasu

W testAtlas po otwarciu z pustego dnia, wyborze Kariera, przeciągnięciu o wektor (24, −38) i dotknięciu node-price odczytano ATLAS_DRAW_MS 110.33,4.72,17.75. Są to jedynie trzy próbki z kodu DEBUG, pod obciążeniem symulatora po pierwszym uruchomieniu. Pierwsza długa próbka uzasadnia ponowne badanie w rozgrzanej sesji. Nie można z niej ustalić przyczyny ani płynności produktu. Nie wyliczono percentyli z tak małej próby.

[Surowe próbkowanie procesu](24-samples.csv) co ok. dwie sekundy za pomocą ps -axo pid,pcpu,rss,comm, z ograniczeniem do procesu aplikacji w izolowanym symulatorze. Kolumna method odpowiada ostatniemu komunikatowi testu XCTest i może obejmować końcówkę poprzedniej sesji. W analizie odrzucić PID 48122 z podglądu Morning, rozdzielać przebiegi po PID i odrzucać próbki procesu przed załadowaniem widoku. W przebiegu PID 48459 o 13:12:27 zarejestrowano 326 704 KiB RSS podczas startu. Nie jest to koszt samej mapy.

Drugi odczyt, testAtlasPolish, sesja z wyborem Kariera → Obiekcje cenowe bez dodatkowego przesunięcia. DEBUG zwrócił czasy rysowania w ms w kolejności 10.75, 2.97, 3.56, 6.98, 3.19, 2.17, 3.04, 2.06, 1.67, 1.54, 1.29, 3.84, 4.78, 0.95. Dla 14 próbek mediana wyniosła 3,005 ms, maksimum 10,75 ms. Są to osobne warunki testu i osobne procesy. Z różnicy nie wynika poprawa wydajności ani wyjaśnienie pojedynczej długiej próbki.

### Ten sam proces podczas gestów i w spoczynku

W testAtlasPolish (PID 49252) wyznaczono okna według znaczników MEASURE_GESTURES, MEASURE_IDLE oraz MEASURE_HIDDEN w dzienniku XCTest. Początek przypadku 13:15:22,932 CET. Wartości kolumny pcpu są odczytem ps na komputerze, a RSS to pamięć rezydentna procesu symulatora, podlegająca m.in. kompresji przez system.

|Okno zarejestrowanych próbek CET|Scenariusz|Próbki|Mediana CPU|Mediana RSS w KiB|Największe RSS w KiB|
|---|---|---:|---:|---:|---:|
|13:17:04–13:17:40|Seria 10 × pinch do 1,55 i powrót gestem 0,55|18|25,55%|113 672|124 048|
|13:18:02–13:18:14|Mapa bez dotyku|7|0%|10 848|43 184|
|13:18:21–13:18:23|Dzisiaj na pierwszym planie, Atlas ukryty|2|3,25%|98 344|116 976|

W tej próbie spoczynek na mapie nie wskazuje na ciągłe znaczące zużycie CPU. Dwie próbki z ukrytą mapą są za krótkie do oceny pracy w tle. Zmiana RSS nie jest dowodem zwolnienia konkretnych obiektów. Przed decyzją o wymianie renderera powtórzyć na rozgrzanym symulatorze bez równoległych kompilacji, a następnie przejrzeć czas rysowania w dłuższym śladzie i wynik Allocations.

## Przełączanie kart pod obciążeniem

W symulatorze po zdarzeniu Tap „Profil” z testAtlasPolish widoczna była przez część przejścia podświetlona karta Profil nad nadal widoczną mapą (12-Transition.png, plik zapisany o 13:18:57 CET). Na kolejnym kadrze widać właściwy Profil (13-Profile.png, plik zapisany o 13:19:02). Oba pliki są w katalogu podanym w [rejestrze](02-RUNTIME.md). To nie jest pomiar opóźnienia od dotknięcia do pierwszej klatki. P2 do odtworzenia bez obciążenia diagnostycznego, zanim zmieni się implementację TabView. Weryfikować zgodność nagłówka i zaznaczenia po każdej zmianie karty. Nie przypisano przyczyny aplikacji.

## Wznowienie czytania • sprawdzenie poprawności

W testEditorial z poziomu spisu wybrano trzeci rozdział „Jak klient wybiera?”, następnie przewinięto, zakończono proces, uruchomiono ponownie i otwarto ten sam kurs przez Dzisiaj. Przed zamknięciem zapisano 24-Pozycja.png, po ponownym wejściu 26-Powrot.png, oba 1320 × 2868. Porównanie całych renderów w RGB przez Pillow ImageChops.difference(...).getbbox() zwróciło (121, 78, 1247, 318). Różnice mieszczą się w górnym pasie. Od współrzędnej y = 318 px do dołu kadru treść została przywrócona bez różnic pikselowych. Na pośrednim 25-Kontynuacja.png widać 52%, rozdział 3 z 4. To dowód dla jednego kursu i tej samej wielkości pisma. Nie dowodzi zgodności po migracji ani zmianie Dynamic Type.
