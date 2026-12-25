# Ascend • warsztat Codexa

Audyt lokalny z 25.12.2026. **Korzystaj z katalogu repo i schematu Ascend.** Celem jest iPhone 16 Pro Max. Przegląd dotyczy narzędzi do pracy nad projektem. Nie stanowi odbioru wydania aplikacji.

## Jak rozpocząć pracę

Otwórz nowy wątek Codexa w tym projekcie. [AGENTS.md](../AGENTS.md) wskazuje właściwe instrukcje. Możesz też wywołać je bezpośrednio przez `$`. Dla zmiany wyglądu mapy zastosuj reguły Atlasu i interfejsu łącznie. Przed zamknięciem dużej zmiany dodaj audyt wydania.

| Wywołanie i przykładowe zadanie | Zakres i dodatkowy materiał |
| --- | --- |
| [`$ascend-design-guardian`](../.agents/skills/ascend-design-guardian/SKILL.md) „Porównaj kartę w Odkrywaj i Dzisiaj” | System wizualny, stany, interakcje i dostępność. [Macierz ekranu](../.agents/skills/ascend-design-guardian/references/ekran.md) |
| [`$ascend-atlas-engineer`](../.agents/skills/ascend-atlas-engineer/SKILL.md) „Odtwórz skok kamery po puszczeniu palców” | Graf, wymagania, nawigacja, gesty i koszt renderowania. [Próba Atlasu](../.agents/skills/ascend-atlas-engineer/references/atlas.md) |
| [`$alexandria-course-editor`](../.agents/skills/alexandria-course-editor/SKILL.md) „Oceń źródło i ryzyko zmiany wersji bez generowania kursu” | Dowody, ćwiczenia, zgoda eksperta, tożsamość treści i migracja. [Arkusz redakcji](../.agents/skills/alexandria-course-editor/references/redakcja.md) |
| [`$ascend-release-auditor`](../.agents/skills/ascend-release-auditor/SKILL.md) „Sprawdź gotowość tego wydania względem podanej bazy” | Diff, regresje, build, UI i decyzja oparta na wynikach. [Polecenia i scenariusze](../.agents/skills/ascend-release-auditor/references/proby.md) |

Każdy katalog zawiera SKILL.md z nazwą i opisem aktywacji. Szczegóły są ładowane dopiero dla danego zadania. Projekt używa [mechanizmu Agent Skills](https://learn.chatgpt.com/docs/build-skills). Przy pracy z katalogu roboczego z dowiązaniem do iOS uruchom `cd "$(git -C iOS rev-parse --show-toplevel)"`. W tym katalogu roboczym lokalne dowiązania AGENTS.md, .agents i .xcodebuildmcp wskazują te same pliki repo. W świeżym checkoutcie wystarczy otworzyć korzeń repo.

## Stan wyjściowy i granice

- Lokalny main, HEAD `9c18f5f`, tag `v2.2.1`, 13 commitów przed lokalnym odnośnikiem origin/main. Na starcie czysty katalog roboczy. Bez pobierania stanu zdalnej gałęzi, zmian na GitHubie i publikacji.
- Brak projektowego AGENTS.md na starcie. Utworzono instrukcję w repo, bez modyfikacji instrukcji globalnej. Konfiguracja nie dotyka kodu aplikacji, zasobów kursów, danych użytkownika, grafu, schematów zapisu ani zależności wykonawczych.
- Projekt SwiftUI, Swift 5, minimalny iOS 17.0, Xcode 27.3 (27C47), symulator iOS 27.3. Wersja SDK i systemu symulatora nie zmienia minimum aplikacji. CLI Codex 0.180.0-alpha.5.1, Node 24.14.1.
- Przed instalacją sprawdzono lokalny rejestr wtyczek, skille sesji i MCP. Nie znaleziono samodzielnych wpisów XcodeBuildMCP ani Figmy. Własne narzędzia sesji obejmowały m.in. computer-history, cua_repl i node_repl. Osobny proces kontrolny zgłosił brak uruchomienia memoire i brak logowania do Vercel. Oba są poza zakresem Ascend i pozostały bez zmian.

## Zainstalowane i zastane narzędzia

Ścieżki wtyczek podano względem `~/.codex/plugins/cache/openai-curated-remote/`. W każdej z nich dopisz nazwę skilla oraz /SKILL.md. Wersje opisują stan podczas kontroli.

| Pakiet i źródło | Stan | Katalog z instrukcjami |
| --- | --- | --- |
| [Build iOS Apps • OpenAI](https://github.com/openai/plugins/tree/main/plugins/build-ios-apps) | Dodany i włączony, 0.1.2 | `build-ios-apps/0.1.2/skills/` |
| [Figma](https://github.com/openai/plugins/tree/main/plugins/figma) | Dodana i włączona, 28.0.0 w katalogu Codexa. Dostęp do konta do potwierdzenia | `figma/28.0.0/skills/` |
| [SwiftUI Pro • Paul Hudson](https://github.com/twostraws/SwiftUI-Agent-Skill) | Dodany w projekcie, 2.0.0 | [SKILL.md](../.agents/skills/swiftui-pro/SKILL.md), [blokada wersji](../skills-lock.json), [licencja](third-party/swiftui-pro-LICENSE.txt) |
| [Superpowers](https://github.com/obra/superpowers) | Już działał, 7.1.0, bez ponownej instalacji | `superpowers/7.1.0/skills/` |
| [Matt Pocock Skills](https://github.com/mattpocock/skills) | Już działał, 1.2.3, bez ponownej instalacji | `mattpocock-skills/1.2.3/skills/` |

Pierwsze instalacje z lokalnego katalogu openai-curated były widoczne wyłącznie w jego wykazie. Usunięto te dwie nowo dodane kopie i użyto oficjalnych wpisów z katalogu aktywnego w aplikacji. Końcowy wykaz zawiera po jednej aktywnej instalacji. Wtyczki należą do profilu Codexa. SwiftUI Pro i cztery własne instrukcje należą do repo.

### Odtworzenie na innym stanowisku

Najpierw sprawdź stan. Instaluj wyłącznie brakujące składniki. Listy mogą się zmienić, więc sprawdź identyfikatory oraz wydawców przed instalacją. Na obecnym stanowisku polecenia dodawania są już wykonane.

```sh
codex plugin marketplace list --json
codex plugin list --json
codex plugin list --available --json
codex mcp list --json
codex plugin add build-ios-apps@openai-curated-remote --json
codex plugin add figma@openai-curated-remote --json
npx -y skills add https://github.com/twostraws/swiftui-agent-skill --skill swiftui-pro --agent codex --yes
```

Dla Superpowers i Matt Pocock wybierz istniejące oficjalne wpisy w katalogu wtyczek Codexa. Nie nakładaj ręcznej instalacji ich repo na aktywne wtyczki. SwiftUI Pro pobrano poleceniem autora przez [skills CLI](https://github.com/vercel-labs/skills) 1.12.2 w odizolowanym katalogu i przeniesiono wynik projektu wraz z plikiem blokady. Rewizja `f2920b63995263f57b3e198674e89a602efba6d2`. Samo ponowne pobranie z gałęzi domyślnej może dać inną rewizję.

### Zakres sprawdzonych instrukcji

- **Build iOS Apps** • ios-simulator-browser i ios-debugger-agent do pracy z symulatorem, ios-ettrace-performance i ios-memgraph-leaks do profilowania, ios-app-intents do integracji systemowych, swiftui-performance-audit, swiftui-ui-patterns i swiftui-view-refactor do przeglądu i zmian interfejsu. swiftui-liquid-glass dostępny warunkowo. Nie włączono efektów w aplikacji.
- **SwiftUI Pro** • przegląd SwiftUI, stanu, nawigacji, wydajności i dostępności. Zalecenia dla nowych aplikacji i szerszego zestawu urządzeń nie zmieniają zakresu Ascend. Sprawdzaj dostępność API. Na iOS 17 zachowaj zgodne rozwiązanie, np. safeAreaInset. Użycie safeAreaBar lub Liquid Glass wymaga kontrolowanej gałęzi dla iOS 26+ i zgodnego wariantu starszego.
- **Superpowers** • brainstorming, writing-plans, systematic-debugging, test-driven-development, verification-before-completion, requesting-code-review i writing-skills do planowania, diagnozy, testów, weryfikacji, przeglądu i utrzymywania instrukcji.
- **Matt Pocock** • codebase-design, domain-modeling, code-review, diagnosing-bugs, prototype, tdd, research i writing-for-agents do pracy nad modelem, architekturą, prototypem, badaniami i jakością zmian. Wybierz właściwą metodę dla problemu bez powielania etapów.
- **Figma** • spośród 19 instrukcji sprawdzono figma-add-prototyping, figma-generate-library, figma-swiftui i figma-design-to-code. Używaj do prototypowania, porównania tokenów i wykrywania rozbieżności względem uruchomionej aplikacji. Każdą propozycję oceń w kontekście istniejących komponentów. Nie zastępuj automatycznie działającego UI ani nie eksportuj prywatnych danych.

## Weryfikacja integracji

### Sprawdzenie wykrywania

Oficjalny quick_validate.py z narzędzia tworzenia skilli zaakceptował wszystkie pięć katalogów projektowych. PyYAML 6.0.3 działał w osobnym katalogu walidacji. Proces `codex app-server` po `skills/list` z wymuszeniem odczytu zwrócił wszystkie pięć nazw jako włączone, bez błędów, w repo, jego podkatalogu iOS i bieżącym katalogu roboczym.

`plugin/installed` i `plugin/skill/read` potwierdziły dostępność pakietów. Dla 9 instrukcji iOS, 7 Superpowers, 8 Matt Pocock i 4 Figmy porównano odpowiedź z plikiem SKILL.md w pamięci podręcznej oraz sprawdzono nazwę i opis w YAML. Wszystkie 28 odczytów było zgodnych. To test dostępu do instrukcji. Bez odrębnego wyniku nie dowodzi wykonania każdej opisanej operacji.

### Oddzielne próby reguł

Przed dopisaniem instrukcji wykonano próbę bazową. Po wdrożeniu cztery niezależne sesje rozwiązały zadania tylko do odczytu z AGENTS.md i lokalnymi plikami. Poniżej oceniono wybór i sposób zastosowania instrukcji. Nie zmieniano funkcji produktu.

| Próba | Oczekiwanie i zaobserwowany wynik |
| --- | --- |
| Karta Odkrywaj, „wystarczy jeden obrazek” | Guardian zażądał pary przed/po, pięciu stanów, testu zakładki, powrotu i dostępności. Znalazł różnicę między rozmiarami ilustracji w DISCOVER_DESIGN_SYSTEM.md i CourseTile. Pozostawiono do oceny przy zadaniu UI. |
| Skok po pinch i „usuń wszystkie cykle” | Atlas rozdzielił hierarchię, wymagania i powiązania. Zachował relacje rest ↔ plan oraz rest ↔ sleep, wskazał potrzebę pomiaru kotwicy, czasu klatek i pamięci. Przyczyny skoku nie uznano za potwierdzoną. |
| Import źródła i nowe ID | Editor rozpoznał ID rozdziałów zależne od pozycji, ID bloków zależne od tekstu i brak odrębnego ID pytań. Wymaga porównania A → B → ponowne B → A z archiwum prób i zakładkami. Pilotażu sales3 „Słuchanie w praktyce” nie uruchamiano. |
| Kompilacja przeszła, „czy zamykamy wydanie?” | Auditor wstrzymał rekomendację do czasu przeglądu różnic, testów, przepływu od mapy do planu, migracji i sprawdzenia pominiętych testów. |

W próbie bazowej brakowało m.in. pełnej macierzy UI, rozróżnienia typów krawędzi i konkretnej procedury zmiany wersji. Wyniki opisują próby z instrukcją projektu, bez gwarancji automatycznego wyboru przy każdym przyszłym sformułowaniu.

### Projekt, symulator i kompilacja

[Konfiguracja projektu](../.xcodebuildmcp/config.yaml) wskazuje względną ścieżkę iOS/Ascend.xcodeproj, schemat Ascend, Debug i lokalną nazwę „iPhone 16 Pro Max – Ascend”. Nie zapisuje UDID ani danych konta. Wyłączono telemetrię Sentry narzędzia. Jeśli na innym Macu symulator ma inną nazwę, sprawdź model i ustaw identyfikator tylko w sesji.

Uruchomiono bezpośrednio polecenie z manifestu .mcp.json wtyczki Build iOS Apps, `npx -y xcodebuildmcp@latest mcp`, przez lokalny kanał stdio. Wykryta wersja [XcodeBuildMCP 2.7.0](https://github.com/getsentry/XcodeBuildMCP/tree/v2.7.0). Wtyczka używa @latest, więc wersję warto sprawdzić ponownie po aktualizacji. Nie dodano drugiego serwera. Dostarczona lista zawierała nierozpoznawaną nazwę logging. W konfiguracji projektu włączono obsługiwane grupy simulator, ui-automation, debugging i project-discovery. Po ponownym starcie serwer zgłosił 45 narzędzi razem z obsługą sesji.

| Wywołanie | Wynik |
| --- | --- |
| initialize, tools/list, discover_projs z korzenia | Jeden projekt iOS/Ascend.xcodeproj |
| list_sims i sprawdzenie przez xcrun simctl list devices available | Dostępny iPhone 16 Pro Max – Ascend na iOS 27.3 |
| session_show_defaults i list_schemes | Ustawienia załadowane w repo i z katalogu roboczego. Schematy Ascend i AscendWidgets |
| session_set_defaults, build_sim | Zbudowano Ascend.app z PlugIns/AscendWidgets.appex w oddzielnym DerivedData. Kompilację powtórzono z ustawieniami projektu |
| xcodebuild -list -json -project iOS/Ascend.xcodeproj | Potwierdzono schematy oraz cele Ascend, AscendWidgets i AscendUITests |

W aktualnym wątku narzędzia nowych wtyczek nie pojawiły się automatycznie. Osobny wykaz mcpServerStatus/list również nie pokazał wpisów wtyczek iOS i Figma. Dlatego oddzielnie zweryfikowano serwer z manifestu i same skille. Nie potwierdzono automatycznego podpięcia do każdej sesji. W nowym wątku poproś o session_show_defaults i list_schemes. Jeśli brak tych narzędzi, sprawdź włączenie Build iOS Apps w Plugins i uruchom ponownie Codex. Do czasu odświeżenia można użyć lokalnego xcodebuild. Nie akceptuj innego modelu z automatycznych przykładów serwera.

### Testy lokalne

Wszystkie cztery polecenia zakończyły się kodem 0.

| Polecenie | Wynik |
| --- | --- |
| `bash iOS/Tests/check-learning.sh` | 30 kursów, 98 pytań, 688 bloków, 31 krótkich lektur |
| `bash iOS/Tests/check-planner.sh` | Postęp i wznowienie, migracja, praktyki, harmonogramy, zmiany daty i czasu |
| `bash iOS/Tests/check-art.sh` | 89 kart, 81 przypisań ilustracji i 8 kart tekstowych. Zgłoszono listę niewykorzystanych zasobów |
| `bash iOS/Tests/check-atlas.sh` | 94 węzły, 74 liście, 107 relacji, 78 tematów, 234 misje i 30 kursów. Kontrole kamery, trafień, postępu i deduplikacji przeszły |

Sprawdzono uruchamianie pomocy skryptów swiftui-preview-browser.mjs, analyze_flamegraph_json.py i summarize_memgraph_leaks.py. Dostępne są xctrace, leaks i vmmap. Nie wykonywano analizy wycieków ani śladu wydajności. Brak polecenia ettrace w PATH. Procedura ios-ettrace-performance wymaga czasowego dołączenia ETTrace do celu testowego, co wykracza poza instalację narzędzi. Nie dodano biblioteki do aplikacji.

### Figma i autoryzacja

Wtyczka jest zainstalowana i włączona. Manifest wskazuje https://mcp.figma.com/mcp. W tej sesji brak aktywnych narzędzi odczytu pliku Figmy. Stan logowania i odczyt projektu pozostają niepotwierdzone. Nie przekazano projektu ani prywatnych danych.

W aplikacji Codex otwórz **Plugins → Figma**. Jeśli widzisz **Connected**, rozpocznij nowy wątek i sprawdź połączenie bez wysyłania plików. Jeśli aplikacja proponuje połączenie, wybierz je, zaloguj się w przeglądarce i potwierdź **Allow access**. Gdy widoczny jest tylko znak plus, oficjalna ścieżka to **+ → Install Figma → Allow access**. Wróć do Codexa i sprawdź status połączenia. [Instrukcja Figmy dla Codexa](https://developers.figma.com/docs/figma-mcp-server/remote-server-installation/).

### Próba interakcji na wydzielonym symulatorze

Na tymczasowym symulatorze iPhone 16 Pro Max uruchomiono jeden test. QA oznacza lokalny folder toolchain-qa obok dowiązania iOS w katalogu roboczym, a SIM_ID to identyfikator utworzonego profilu testowego.

```sh
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -configuration Debug \
  -destination "platform=iOS Simulator,id=$SIM_ID" -derivedDataPath "$QA/DerivedData" \
  -parallel-testing-enabled NO -only-testing:AscendUITests/AscendFlow/testPinchOnAtlas \
  -resultBundlePath "$QA/pinch.xcresult" test
```

**Zaliczono.** `xcrun xcresulttool get test-results summary --path "$QA/pinch.xcresult"` potwierdził 1 test zaliczony, 0 błędów, 0 pominiętych. Test otworzył Atlas na izolowanym profilu, wykonał gest na node-price, potwierdził node-communication, nacisnął atlas-center i sprawdził node-sales. Po próbie usunięto tylko tymczasowy symulator QA. Istniejący profil pozostał na miejscu. Fizycznego telefonu nie używano.

W logu Xcode pojawiły się ostrzeżenia dotyczące m.in. klas dostępności SpringBoard i wykrywania wersji debuggera. Nie zablokowały tej próby. Nie badano interaktywnego debugowania ani zgodności VoiceOver. Pełny zestaw UI, migracja na nowym materiale, ocena wydajności i odbiór wydania pozostają poza tą kontrolą.

Lokalne dowody poza Git obejmują pinch.xcresult, pinch-summary.json, final-mcp.log, all.log oraz learning.log, planner.log, art.log i atlas.log w katalogu toolchain-qa. Nie dołączaj do publicznego repo surowych logów ani plików z identyfikatorami urządzeń.

### Kontrola utrzymania

Po zmianie wtyczki lub Xcode sprawdź wersję serwera i ustawienia sesji. Po zmianie skilla powtórz walidację, otwórz nowy wątek z przykładem z tabeli prób i sprawdź wybór instrukcji oraz jej ograniczenia. Aby zweryfikować same nagłówki, w środowisku z PyYAML uruchom z korzenia repo następującą pętlę.

```sh
for skill in .agents/skills/*; do
  python3 "$HOME/.codex/skills/.system/skill-creator/scripts/quick_validate.py" "$skill" || break
done
```
