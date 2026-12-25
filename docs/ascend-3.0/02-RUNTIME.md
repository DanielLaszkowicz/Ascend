# Próba aplikacji w izolacji

Nowy iPhone 16 Pro Max o nazwie AscendAuditUI, iOS 27.3 (24C64), Dynamic Type large odczytany przez simctl ui. Wyłącznie lokalny Debug, język polski. Własny katalog DerivedData i lokalny DEVELOPER_DIR, bez zmiany xcode-select. W zbudowanym Info.plist aplikacji i osadzonego rozszerzenia widnieje 1.0 (1) oraz minimum 17.0. Numer linii produktu z Git jest niezależny.

Polecenia bazowe z katalogu repozytorium (SIM oznacza nowy symulator, QA pusty katalog tymczasowy).

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
SIM=$(xcrun simctl create AscendAuditUI com.apple.CoreSimulator.SimDeviceType.iPhone-16-Pro-Max com.apple.CoreSimulator.SimRuntime.iOS-27-3)
QA=$(mktemp -d)
xcrun simctl boot "$SIM"
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath "$QA/dd" build
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -destination "platform=iOS Simulator,id=$SIM" -derivedDataPath "$QA/dd" -parallel-testing-enabled NO -resultBundlePath "$QA/ui.xcresult" test
```

[Implementacja przypadków](../../iOS/UITests/AscendFlow.swift) • [Mapa ekranów](02-CURRENT-STATE-AUDIT.md) • [Indeks widoków](02-SWIFTUI.md) • [Odbiór dostępności](25-ACCESSIBILITY.md)

Wynik kompilacji to BUILD SUCCEEDED. Nie porównywać czasu zimnego startu świeżego symulatora z uruchomieniem aplikacji. Pierwsze uruchomienie usług systemowych trwało kilka minut.

## Zrzut kontrolny

Zainstalowano lokalną kompilację przez simctl install. Uruchomiono pl.danny.ascending947 ze zmiennymi SIMCTL_CHILD_ASCEND_DAY_PREVIEW=Morning i SIMCTL_CHILD_ASCEND_TEST_SESSION ustawioną na nowe UUID oraz argumentami -AppleLanguages '(pl)' -AppleLocale pl_PL. Ten test korzysta z przygotowanej zawartości demonstracyjnej. Stan nie pochodzi z telefonu. Czas na pasku systemu jest rzeczywisty, a powitanie pochodzi z symulacji poranka. Zweryfikowany wizualnie plik 1320 × 2868 px znajduje się poza repo w katalogu ~/Documents/ChatGPT/Ascend/Ascend-3.0-Audit/01-Morning.png.

Dzisiaj pokazuje powitanie, trzy zadania i 60 minut, tydzień od 21 do 27, aktywny piątek, główną „Rozgrzewkę sprzedażową” i dwie pierwsze sekcje planu. Ilustracja słuchawki mieści się w karcie. Tytuł i akcja startu są widoczne bez przewijania. Ta sama rozgrzewka występuje jako priorytet oraz wiersz z osobnym przyciskiem ukończenia. To powtórzenie wizualne, bez dowodu na duplikat danych. P3 sprawdzić, czy użytkownik prawidłowo rozróżnia rozpoczęcie od zaliczenia. Zachować widoczność zadania w planie i przetestować oznaczenie wiersza symbolem priorytetu. Widoczna nad dolnym paskiem jedynie część kolejnego nagłówka sugeruje przewijanie, więc w próbie z większym tekstem sprawdzić osiągalność ostatniej grupy.

## Kolejne kadry • stan Empty i przejście do kursu

Pliki w tym samym katalogu, zarejestrowane przez simctl io w trakcie przebiegu testAtlas. Ocena po oględzinach.

|Plik|Wejście i widoczny rezultat|Wniosek|
|---|---|---|
|02-Empty.png|Start ze stanem Empty. Dwa tekstowe odnośniki pod pustym planem, dwie lektury i refleksja.|P2 „Zaplanuj pierwsze zadanie” i „Wybierz cel i ścieżkę” konkurują kolorem. Sprawdzić wariant, w którym tylko pierwsza akcja jest wypełniona. Zachować możliwość dodania zadania bez konfiguracji profilu.|
|03-Overview.png|Ascend → pięć podpisanych obszarów, dolne podsumowanie i dwa narzędzia w nagłówku.|Zachować przestrzeń między dziedzinami i stale dostępne centrowanie.|
|04-Career.png|Wybrano Karierę → trzy podpisane gałęzie i 20 tematów.|Potwierdzono ryzyko niejednoznacznych ikon z analizy archiwalnej. Brak danych o realnym błędzie użytkownika.|
|05-Price.png|Po przesunięciu i wskazaniu Obiekcji cenowych widoczne narożniki, ścieżka, licznik 0/3 i 22 min.|Zachować kontrastowy wybór oraz skrót do szczegółów. Oznaczyć, czy minuty obejmują całą grupę czy następny kurs.|
|06-Detail.png|Otwarta karta tematu ze wstępem, następnym kursem i pięcioma licznikami.|P3 pięć zer przy pierwszym wejściu zajmuje przestrzeń na działanie. Porównać skrócony pusty stan z odnośnikiem do szczegółów postępu.|
|07-Course.png|Rozpoczęto kurs „Za drogo”. Widoczny czas lektury i praktyki, cel oraz pierwszy rozdział.|Zachować bezpośrednie przejście do treści bez drugiej strony powitalnej.|

Kurs otwarto z wybranego węzła za pomocą dwóch stuknięć (panel, następnie rozpoczęcie). Po wyborze trzeciego rozdziału i powrocie przez Odkrywaj ponownie widoczna była wybrana kompetencja. To obserwacja tej jednej trasy.

Uzupełnienia w tej samej sesji. 07b-Return.png pokazuje powrót z Odkrywaj do wybranego węzła. 08-Search.png potwierdza, że wpis „sprzedaz” bez polskich znaków znajduje „Sprzedaż” i „Sprzedaż B2B”. Nazwa rodzica rozróżnia wyniki. 09-Layers.png pokazuje pięć opcji widoczności i pięć przełączników dziedzin. Pierwsza grupa zawiera znacznik wyboru, co warto zachować. P3 przy przewijaniu w dół sprawdzić, czy użytkownik potrafi znaleźć reset i listę kompetencji, których nie widać w pierwszym kadrze.

10-Editor.png pokazuje formularz planowania ćwiczenia „Trzy wersje obiekcji” z datą, porą, kategorią, źródłem i powiązaniem z Atlasem. 11-Plan.png po zapisie pokazuje jedną pozycję trwającą 9 min. Skrót priorytetu obejmuje tylko pierwsze zdanie, bez pełnego kryterium wykonania. P2 przy wejściu w ćwiczenie należy udostępnić pełen opis i wskazówkę, jak ocenić wynik. Przed zmianami zachować powiązanie z kompetencją i bezpośrednią drogę z edytora do mapy.

## Zakończone przypadki XCTest

Pełny lokalny przebieg rozpoczęto poleceniem test powyżej. Ścieżka robocza QA to /tmp/ascend-ui.ej6fNs, plik tekstowy ui. Przed zamknięciem xcresult wyniki jednostkowe odczytano z komunikatu Test Case. Czas wykonania obejmuje oczekiwanie i celowe pauzy, nie jest benchmarkiem.

|Przypadek|Rezultat|Zakres dowodu|
|---|---|---|
|testAtlas|Zaliczony, 217,406 s|Rozdział 3 w Odkrywaj, zachowana ramka node-price, wyszukiwanie, warstwy, planowanie, obecność check-practice-sales7, dotknięcie zaliczenia, powrót z edytora i przywrócenie wyboru po ponownym starcie. Test nie sprawdza ponownie stanu zaliczenia po tym restarcie.|
|testAtlasPolish|Zaliczony, 302,652 s|Pięć dziedzin, szczegóły Planu treningu i Odpoczynku, gesty pan i pinch, brak 0/0 w szczegółach odpoczynku, 20 kolejnych zmian powiększenia, przechodzenie między kartami, powrót z ekranu głównego. Ocena kadrów 12–16 w [wydajności](24-PERFORMANCE.md) i [dostępności](25-ACCESSIBILITY.md). Pliki 14-Fitness, 15-Recovery, 16-Zoom pokazują Formę, Odpoczynek oraz pośrednią skalę po zmniejszeniu.|
|testCategories|Zaliczony, 37,515 s|Wybranie Dla Ciebie, Wygląd, Styl, Kariera, Relacje, Forma potwierdzone isSelected. Kadry 17-Look, 18-Training, 19-Sales pokazują różne ilustracje i spójny układ ścieżki, rekomendacji i zakładek. P3 przy środkowym wyborze Kariera lewy skraj wcześniejszej zakładki jest częściowo zasłonięty. Sprawdzić przewijanie całymi pozycjami przy zachowaniu widoczności aktywnego filtra.|
|testEditorial|Zaliczony, 254,333 s|Odkrywaj → Kariera → Sprzedaż konsultacyjna → kurs i zapis → spis → wznowienie przez Dzisiaj → podsumowanie i plan → trzy pytania → ukończenie i kolejny kurs → zakładki po restarcie → realizacja ćwiczenia i cofnięcie. Osobny test porównania pozycji po powrocie opisano w [wydajności](24-PERFORMANCE.md).|
|testFreshSimulator|Niezaliczony, 83,239 s|Przejście przez badania, suplementy, leki, zaliczenie kroku i sprawdzenie po ponownym starcie doszły do drzewa. AscendFlow.swift:50 nie znaleziono „Śledź misję” po stuknięciu star-1. Profil i podgląd widżetów nie zostały osiągnięte przez tę metodę.|
|testPinchOnAtlas|Zaliczony, 20,195 s|Na symulatorze sprawdzono zmianę skali i ponowne centrowanie przez kontrolki dostępności węzłów.|
|testPolish|Zaliczony, 122,068 s|Krótkie lekcje, zapis i usunięcie z zapisanych, oznaczenie jako przeczytane, dodanie sugerowanej nauki do planu i ponowne otwarcie aplikacji. 34-Biblioteka, 35-Odczyt i 36-Dodany pokazują te stany.|
|testReadStatus|Zaliczony, 53,918 s|„Przeczytano” pozostaje na kaflu po powrocie do rozdziału i restarcie. 37-Koszula pokazuje jednocześnie niezaznaczony quiz i przycisk ukończenia kursu. 38-KoniecSciezki obejmuje dziesięć pozycji ścieżki sprzedaży.|
|testRoutineDay|Zaliczony, 44,176 s|Zaliczenie i cofnięcie, przeniesienie wystąpienia na jutro, restart i wybór następnego dnia. Test wymaga obecności obu różnych identyfikatorów. 39-Przelozenie pokazuje wizualnie identyczne pozycje.|
|testToday|Zaliczony, 88,156 s|Nowe zadanie „Plan rozmowy”, budżet czasu, zmiana trybu na lekki, otwarcie i zapis formularza refleksji, ponowny start z zachowanym priorytetem.|

**Wynik końcowy ui.xcresult** — 10 wykonanych, 9 zaliczonych, 1 niezaliczony, 0 pominiętych. Zweryfikowano przez xcrun xcresulttool get test-results summary. Status zestawu Failed. Nie zatwierdzać wydania na tej podstawie.

## Odtworzenie niezaliczonej ścieżki

1. Na oddzielnym symulatorze przejść z Dzisiaj przez Zdrowie, wrócić i zaliczyć mission-1-0. Po restarcie XCTest potwierdził „Cofnij wykonanie” i wysłał dotknięcie w punkcie (14,4, 866,4) blisko krawędzi dolnej nawigacji. Nie sprawdził zmiany stanu po cofnięciu. Na późniejszym drzewie nadal widnieje 1/3. Nie jest to dowód uszkodzenia zapisu. Dodać oddzielny test przewijający cały wiersz ponad pasek i potwierdzający etykietę oraz stan po restarcie.
2. Ascend → Warstwy → przewinięcie → Wszystkie tematy → Kadry bazowe. Załącznik testFreshSimulator-Drzewo.png pokazuje aktywną misję. Diagnostyka potwierdza dostępny do dotknięcia punkt (220,0, 413,6) w obszarze star-1 i zakończone wysłanie zdarzenia. Po 5,3 s nadal brak przycisku „Śledź misję”.
3. W lokalnym fresh-hierarchy.txt, wiersze 75–77 oraz 105, po dotknięciu nadal widać pasek „Drzewo rozwoju”, przycisk Wstecz o etykiecie „Tydzień 1” i star-1 „Kadry bazowe” 1/3. Nie znaleziono również alternatywy „Przestań śledzić”. Warunkiem w [TopicScreen](../../iOS/App/Ascend.swift#L480) jest nieukończona misja, więc powinna istnieć jedna z tych akcji po udanym wejściu.
4. P1 dla trasy z drzewa. Przy diagnostyce rozdzielić [NavigationStack arkusza](../../iOS/App/SkillAtlas.swift#L193), [cel Int w Warstwach](../../iOS/App/SkillDetail.swift#L91) i [cel Int głównej karty](../../iOS/App/Ascend.swift#L63). Sprawdzić kolejność wpisów stosu. W testach najpierw potwierdzać nagłówek „Tydzień 1”, potem poprawną akcję śledzenia oraz oba kroki wstecz. Nie wydłużać mechanicznie timeoutu.

## Powtórzenie diagnostyczne poza repozytorium

Po zakończeniu pełnej próby skopiowano App, Widgets, Shared, Config, Ascend.xcodeproj i UITests do osobnego katalogu tymczasowego. Porównanie diff -qr źródeł App, Shared i Widgets nie zwróciło różnic. Tylko do kopii UITests/AscendFlow.swift dopisano metodę testAuditOnly z lokalnego pliku probe-harness.txt. Uruchomiono build-for-testing i test-without-building wyłącznie dla tej metody na tym samym wydzielonym symulatorze. To obserwacja diagnostyczna, nie zmienia wyniku oryginalnego zestawu. W szczególności metoda nie wymusza asercją, że wybór węzła zadziała.

**Powtórzenie P1.** Po otwarciu drzewa i wybraniu star-1 nadal widoczny był nagłówek „Drzewo rozwoju”, także w późniejszym odczycie około 10 s po wysłaniu zdarzenia. Nie znaleziono żadnego z wariantów akcji śledzenia. W tym samym kroku o 13:39:25 lokalny log aplikacji zawiera komunikat Invalid Configuration o wielokrotnej rejestracji navigationDestination dla Swift.Int i pierwszeństwie celu najbliżej korzenia stosu (probe-warning.txt). W pierwotnym eksporcie tekstowym tej konkretnej linii nie znaleziono. To mocna wskazówka diagnostyczna, jeszcze nie dowód, że jedna zmiana naprawi przejście. Priorytetem jest jeden właściciel ścieżki misji oraz jednoznaczny typ celu w obrębie arkusza, bez zmiany identyfikatorów tematu w danych.

Przy pierwszym wejściu w Profil XCTest nie otrzymał potwierdzenia bezczynności w ciągu 60 s i zebrał diagnostykę. Następnie dotarł do galerii widżetów. Bez odrębnego profilu nie przypisywać tej zwłoki konkretnemu elementowi UI.

**Kontrola alternatywnego wejścia.** Kadry probe-Tree, probe-AfterTap i probe-Settled pokazują wciąż tę samą listę węzłów. Po użyciu Wstecz na probe-Back.png widać pusty arkusz z żółtym trójkątem zamiast szczegółów lub warstw. Po ponownym uruchomieniu aplikacji i otwarciu `ascend://topic/1` przez XCUIApplication.open widoczne są „Tydzień 1”, „Kadry bazowe”, 1/3 i „Śledź misję” na probe-DeepLink.png. Różnica lokalizuje problem w ścieżce nawigacji z drzewa, nie w braku treści czy nieaktualnej nazwie przycisku. Naprawy nie wdrażano.

Probe-Profile, probe-Widgets i probe-WidgetsLower pokazują poziom, następną misję i dwa warianty planu w galerii aplikacji. Zapis 10 XP i 1/3 jest zgodny z widokiem otwartym przez adres. Nie potwierdzono aktualizacji widżetów na ekranie systemowym ani powiązania przyczyny z wcześniejszym cofnięciem. Probe-AX5 i probe-AX5Scrolled pokazują powiększony tekst. Szczegóły w [dostępności](25-ACCESSIBILITY.md).

Oddzielny wynik probe.xcresult to zakończony scenariusz diagnostyczny testAuditOnly (443,176 s). Nie jest zaliczeniem testFreshSimulator. Otwarta pozostaje regresja wejścia do misji. [Indeks materiałów](02-EVIDENCE.md) obejmuje wszystkie 62 nazwane zrzuty pierwotnego zestawu, 40 dodatkowych kadrów i 10 kadrów diagnostycznych. Zestawy zawierają powtórzenia.

Nie przeprowadzono pełnego przejścia przez wszystkie kombinacje ustawień, importu, zmiany daty systemowej, migracji starego profilu, awarii zapisu, ponownego uruchomienia bez sieci ani pracy pod iOS 17. Wynik z iOS 27.3 nie jest testem minimalnej wersji systemu.
