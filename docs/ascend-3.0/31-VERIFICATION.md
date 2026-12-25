# Rejestr weryfikacji • 25.12.2026

## Środowisko i zakres

Repo lokalne, main na 9c18f5f oznaczonym v2.2.1, 13 commitów przed lokalnym origin/main. Nie porównywano ze zdalnym GitHubem. Na wejściu nieśledzone .agents/, .xcodebuildmcp/, AGENTS.md, docs/AGENT_TOOLCHAIN.md, docs/third-party/ oraz skills-lock.json. Nie zmieniano ich. Nie uruchamiano generatora produkcyjnego, nie zmieniano schematów ani wersji aplikacji. Brak zmian w iOS i learning. Tryb offline pozostaje wymaganiem.

|Narzędzie|Wynik|
|---|---|
|Skille checkoutu|Odczyt instrukcji design-guardian, atlas-engineer, alexandria-course-editor, release-auditor i swiftui-pro. Zastosowano ograniczenia projektu, częściowy przegląd SwiftUI.|
|Build iOS Apps|Katalog zawiera dziewięć pozycji wymienionych w briefie. XcodeBuildMCP session_show_defaults i discover_projs potwierdziły projekt. list_schemes i list_sims zwróciły błędy odnalezienia narzędzi xcrun. To nie jest pełna weryfikacja MCP.|
|Xcode CLI|DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer na czas poleceń, xcodebuild -list -project iOS/Ascend.xcodeproj potwierdził Ascend i AscendWidgets, xcrun simctl list devices potwierdził AscendAuditUI. [Procedura i wynik](02-RUNTIME.md).|
|Figma|Obecne wszystkie 10 wskazanych instrukcji. Odczyt figma-use oraz reguł prototypowania. Katalog wtyczek zwrócił Figmę. [Prywatny plik, eksporty i testy](32-FIGMA-INDEX.md).|
|Matt Pocock i Superpowers|Sprawdzono nazwy 7 i 6 żądanych skilli w lokalnych katalogach. Nie testowano osobno działania każdego workflow. Brak instalacji.|
|Limity|Bez testu dystrybucji, urządzenia fizycznego, Apple Health, kontenerów chmurowych, profilowania Instruments, LLDB i obciążenia baterii. Zainstalowana instrukcja nie oznacza uruchomienia narzędzia.|

## Powtarzalne próby

Z katalogu repo po odczytaniu skryptów wykonano kolejno poniższe polecenia. Każde zwróciło 0, każde używa własnego tymczasowego katalogu.

|Polecenie|Wynik|
|---|---|
|bash iOS/Tests/check-planner.sh|[Zaliczone](planner.txt) • m.in. migracja, dzień nocny, DST, rutyny, edycja i priorytet|
|bash iOS/Tests/check-learning.sh|[Zaliczone](learning.txt) • 30 kursów, 98 pytań, 688 bloków, 31 krótkich lektur|
|bash iOS/Tests/check-art.sh|[Zaliczone](art.txt) • 74 elementy, 89 kart, 81 przypisań i 8 kart tekstowych|
|bash iOS/Tests/check-atlas.sh|[Zaliczone](atlas.txt) • 94 węzły, 74 liście, 107 relacji, 78 tematów, 234 misje, 30 kursów, kamera i kompatybilność|

W docs/ascend-3.0 uruchomiono node verify.cjs, node verify-atlas.cjs oraz node verify-kit.cjs z dostępnym modułem playwright przez NODE_PATH i lokalnym Chrome. Zrzuty HTML są reprodukowalne w checkoutcie dzięki względnym odnośnikom do 2A. Chrome służy wyłącznie do odtworzenia plansz i makiet, nie do oceny wydajności iOS.

- 15 ramek 440 × 956, 12 odwołań do rycin w planszy, zero brakujących i zero przekroczeń wysokości po korekcie. Wcześniejsza kolizja przycisku z listą w Profilu oraz na karcie kursu usunięta. Oględziny eksportów directions, days, widgets, library i atlas-world.
- 8 scenariuszy, 49 kolejnych kroków, zamknięcie, wznowienie i powrót na drugim kroku każdej ścieżki. Sprawdzono komunikat po błędnej decyzji i błędnym quizie, a potem poprawną odpowiedź. To nie jest pokrycie wszystkich kombinacji.
- Przejście po hierarchii Atlasu objęło 94 ID i 30 kursów. Wyszukanie „słuchanie”, otwarcie kursu, powrót do zapytania i filtr czterech luk przeszły. 39 zestawów, 135 wizualizacji stanu bez przepełnienia ramki i brakującej wartości tekstowej. [Kontrast](07-DESIGN-SYSTEM.md) dotyczy obliczonych par, nie wszystkich możliwych renderów.
- Kontrole w Figmie 1–6 opisano w [wynikach](32-FIGMA-INDEX.md). W Brave przeszedłem przyciskami wszystkie 8 głównych ścieżek od indeksu do indeksu (49 kroków). W planie dnia sprawdziłem również zadanie, pauzę, wznowienie na tym samym kroku i dwukrotny powrót. Pozostaje odbiór właściciela oraz test pobocznych interakcji.
- Kompatybilność jest zweryfikowana jedynie w granicach istniejących testów i braku zmian produkcyjnych. Nie otwierano osobistych zapisów. Brak testu przyszłej migracji wersji kursu, pełnej sesji 30 min lektury, odłączenia sieci, VoiceOver i rzeczywistego odświeżenia na SpringBoard. Nie udziela się rekomendacji wydania.

## Kontrola spójności plików

python3 check-docs.py sprawdza lokalne linki Markdown i zakresy numerów wierszy, nie potwierdza dostępności stron internetowych. Waliduje unikalność ID, liczbę kursów, węzłów i zadań, dokładne duplikaty nazw oraz brak cykli i brakujących zależności. Ręczna kontrola rozróżnia wczesną korektę etykiet widżetu (08) od późniejszej integracji (27–28). node verify-index.cjs sprawdził 136 pozycji na planszy, zmianę filtra, otwarcie zależności backlogu oraz indeks dokumentów. node verify-draft.cjs dotyczy tylko lokalnej atrapy API.

Lokalne SVG przygotowano przez node export-svg.cjs. Zweryfikowano parsowanie XML wszystkich 26 plików i istnienie wskazanych plików graficznych. Obejrzano render C-Dzisiaj.svg. W 11 układach Dzisiaj potwierdzono załadowanie rycin i odstęp między ostatnim wierszem a przyciskiem. Eksport SVG nie jest odbiorem w Figmie.

[Kontrola podsumowania](verify-outcome.cjs) wykonała w Chrome dwie kolejne próby 3/3 oraz 0/3, sprawdziła rozdzielenie najlepszego i ostatniego wyniku, potwierdzenie i cofnięcie praktyki. To dodatkowa próba projektowa po obserwacji testEditorial.

## Zbiorczy wynik iOS

**Testy UI niezaliczone.** Odczyt ui.xcresult przez xcresulttool, potwierdzony przez summary.json i tests.json. Z 10 przypadków 9 zaliczonych, 1 niezaliczony, 0 pominiętych. Dokładne kroki i późniejsze próby w [rejestrze symulatora](02-RUNTIME.md). W testFreshSimulator po stuknięciu star-1 asercja z [wiersza 50](../../iOS/UITests/AscendFlow.swift#L50) po 5 s nie znajduje „Śledź misję”. Nie traktuj próby diagnostycznej jako zmiany tego wyniku. Nie wyciągaj wniosków o fizycznym telefonie z czasu wykonywania automatyzacji.

Prywatny katalog obok dowiązania iOS w przestrzeni roboczej nosi nazwę Ascend-3.0-Audit. Plik gallery.html grupuje 62 oryginalne obrazy test*.png z 10 przypadków. Skrypt gallery.py sprawdził rozmiar 1320 × 2868 każdego z nich. Zrzuty, podglądy, hierarchia i raporty xcresult pozostają poza repozytorium. Dodatkowe kadry z ręcznego uruchomienia i ponownych prób nie zwiększają liczby 62.

**Próba kontrolna.** gallery.html zawiera dodatkowo 10 obrazów probe-*.png, łącznie 72 obrazy. Dla tej samej misji link ascend://topic/1 pokazuje „Śledź misję”, a w drzewie krok nie działa drugi raz. Po cofnięciu widać pusty arkusz z trójkątem ostrzegawczym. SwiftUI zgłosił powtórną rejestrację celu Int. [Kryteria poprawki](10-NAVIGATION.md). Profil i galeria podglądowa widżetów dostępne w osobnym przebiegu. Próba AX5 ujawniła obcięcie opisu. Próba kontrolna nie stanowi zaliczenia testFreshSimulator.
