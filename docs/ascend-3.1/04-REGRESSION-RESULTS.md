# Regresja Phase 1

## Środowisko i dowody

25 grudnia 2026. Xcode 27.3 (27C47), Swift 6.4.4, iOS Simulator 27.3 (24C64). Osobny symulator Ascend 31 QA, iPhone 16 Pro Max. Build z projektem iOS/Ascend.xcodeproj i schematem Ascend. Minimum 17.0 w czterech wynikowych Info.plist (aplikacja i rozszerzenie w Debug oraz Release). Brak runtime 17. Nie zmieniano domyślnej instalacji narzędzi systemowych. Poniższe nazwy dowodów są względne wobec lokalnego katalogu QA31 w katalogu roboczym poza repozytorium.

| Próba | Baza | Po zmianie | Dowody |
|---|---|---|---|
| check-planner.sh | PASS | PASS | base-planner.log, final-planner.log |
| check-learning.sh | PASS | PASS | 30 kursów, 98 pytań, 688 bloków, 31 krótkich lektur |
| check-art.sh | PASS | PASS | base-art.log, final-art.log, raport niewykorzystanych zasobów |
| check-atlas.sh | PASS | PASS | 94 węzły, 74 relacje, 78 tematów i 234 kroki, kamera, filtry |
| Tests/main.swift | PASS | PASS | main.log, 182 dni, 234 kroki, import, blokady, zapis, cel i aktywność |
| check-phase1.sh | Nowa próba | PASS | final-phase1.log, runs4. Siedem grup komunikatów, skrypt nie raportuje liczby asercji |
| Debug aplikacji i widżetów | Powstał produkt użyty do odtworzenia usterki | PASS | compile4.log, products.log |
| Release na symulator bez podpisu | Nie wykonywano | PASS | release.log, products.log |
| testFreshSimulator | FAIL | PASS | pre.xcresult, before-star.png, swiftui-before.log, core.xcresult, after, swiftui-after.log |

Pierwszy start nowego symulatora zatrzymał się na uruchamianiu. Po ponownym uruchomieniu tej samej instancji bazowy test ominął przy przewijaniu Wszystkie tematy. Na niezmienionym produkcie powtórzono przejście za pomocą AXe. Po naciśnięciu star-1 nadal było widoczne drzewo, bez przycisku śledzenia. Zarejestrowano błąd SwiftUI dla Swift.Int. Nie potwierdzono niezależnie pustego arkusza po cofnięciu. Stan stosów ustalano na podstawie kodu, widocznych ekranów i logu, bez zrzutu wewnętrznych tablic SwiftUI.

W próbach pośrednich wykryto zasłonięcie ukończonego kroku przez pasek kart, ponowne uruchamianie procesu przez XCUIApplication.open i brak widocznego przycisku anulowania w systemowym popoverze. Skorygowano przewijanie, użyto XCUISystem do testowania aktywnej aplikacji i jawnego alertu odrzucania. Zachowano pierwotny limit 5 s na przycisk śledzenia. core.xcresult zawiera oba udane testy testFreshSimulator i testExternalRoutesAndDraft, zero błędów i pominięć. nav2 i nav3 są próbami pośrednimi z błędami. W obu przeszły testPracticeLinkAfterMove i testUnreadableJournal.

Xcode zgłaszał też błąd 72 podczas dodatkowego zbierania diagnostyki symulatora. Aktywny xcode-select wskazuje CommandLineTools. Niezależny odczyt przez simctl z DEVELOPER_DIR działał. Wyniki odczytano z xcresulttool, a załączniki wyeksportowano oddzielnie. Ostrzeżenie o pominięciu ekstrakcji App Intents dotyczy runnera UI i występowało także w bazie. Release bez ostrzeżeń kompilatora.

## Pomiary

Porównano dwa wykonania identycznego sterownika Swift na macOS, z plikami pobranymi lokalnie przez git show z bazy i z bieżącego checkoutu. Counter dziedziczy po UserDefaults i liczy wywołania set w osobnych domenach dla syntetycznego dziennika. Po 100 identycznych przypisaniach wynik spadł ze 100 do 0. Po 100 różnych zmianach imienia wynik wyniósł 100 w obu wersjach. Dowody w bench.swift i bench.log. To liczba zleceń, nie operacji dyskowych. Bez porównywalnych pomiarów czasu zimnego startu, otwarcia kursu, pamięci i FPS. Bazowe wejście do tematu nie dochodziło do celu. Czas XCTest obejmuje koszty automatyzacji i nie określa wydajności telefonu.

W Debug testAtlas zebrał 25 wartości ATLAS_DRAW_MS, mediana 1,88 ms, maksimum 16,74 ms. testAtlasPolish zebrał 22 wartości, mediana 1,56 ms, maksimum 3,50 ms. To koszt rysowania w SkillMap, bez pełnego czasu prezentacji klatki. Podczas drugiej próby co ok. 2 s próbkowano RSS procesu przez ps. Zakres 32,8–263,0 MiB w 75 próbkach od części przed gestami do powrotu z tła. Zmienna presja pamięci hosta i brak porównywalnej próby bazowej wykluczają wnioski o wycieku lub poprawie. Źródła w regression.log, atlas-memory.log i metrics.py.

## Odtworzenie

Poniższe polecenia należy wykonywać z katalogu repo. Wartość S wskazuje wyłącznie dedykowany symulator QA. Pliki z wynikami powstawały poza repo, każde wywołanie xcodebuild miało osobne -resultBundlePath. W testach symulatora każdy scenariusz tworzy własny identyfikator sesji.

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
Q="$HOME/Documents/ChatGPT/Ascend/QA31"
S=450C9551-FF2B-4B78-BD42-1C51286DFFA1
for check in planner learning art atlas; do bash "iOS/Tests/check-$check.sh"; done
TZ=Europe/Warsaw bash iOS/Tests/check-phase1.sh
(cd iOS && swiftc Shared/Plan.swift Tests/main.swift -o "$Q/progress2" && "$Q/progress2")
common=(-project iOS/Ascend.xcodeproj -scheme Ascend -destination "platform=iOS Simulator,id=$S" -parallel-testing-enabled NO -derivedDataPath "$Q/dd")
xcodebuild "${common[@]}" -resultBundlePath "$Q/compile4.xcresult" -jobs 2 build-for-testing
xcodebuild "${common[@]}" -resultBundlePath "$Q/release.xcresult" -configuration Release -jobs 1 CODE_SIGNING_ALLOWED=NO build
xcodebuild "${common[@]}" -resultBundlePath "$Q/core.xcresult" -only-testing:AscendUITests/AscendFlow/testFreshSimulator -only-testing:AscendUITests/AscendFlow/testExternalRoutesAndDraft test-without-building
xcodebuild "${common[@]}" -resultBundlePath "$Q/regression.xcresult" -skip-testing:AscendUITests/AscendFlow/testFreshSimulator -skip-testing:AscendUITests/AscendFlow/testExternalRoutesAndDraft -skip-testing:AscendUITests/AscendFlow/testUnreadableJournal -skip-testing:AscendUITests/AscendFlow/testPracticeLinkAfterMove test-without-building
```

## Kolejne przebiegi

W regression.xcresult na produkcie compile4 przeszło 9 z 10 testów. PASS uzyskały testAtlas, testAtlasPolish, testCategories, testEditorial, testPinchOnAtlas, testPolish, testReadStatus, testRoutineDay i testToday. Jeden FAIL w testColdRoutes. Po wejściu w szczegóły poprawnego wystąpienia XCTest wybrał zasłonięty przycisk Dzisiaj. Punkt dotknięcia w logu wynosił (-1, -1), a w zapisie pozostało jutro. Test wybiera teraz widoczny przycisk przez isHittable i czeka na zamknięcie edytora. Nie obniżono oczekiwań dotyczących daty ani wykonania.

W końcowej kontroli rozszerzono osłonę przed fałszywym ukończeniem dnia na nieznany krok w zapisanej agendzie. Zestaw CLI powtórzono (runs5). Debug i Release zbudowano ponownie (compile5 i release5). Ostatni przebieg powtarza ścieżki bezpośrednio związane z prezentacją dnia i trasami. Pozostałe testy UI odnoszą się do poprzedniego produktu.

```bash
xcodebuild "${common[@]}" -resultBundlePath "$Q/compile5.xcresult" -jobs 2 build-for-testing
xcodebuild "${common[@]}" -resultBundlePath "$Q/release5.xcresult" -jobs 1 -configuration Release CODE_SIGNING_ALLOWED=NO build
xcodebuild "${common[@]}" -resultBundlePath "$Q/verification.xcresult" -only-testing:AscendUITests/AscendFlow/testFreshSimulator -only-testing:AscendUITests/AscendFlow/testExternalRoutesAndDraft -only-testing:AscendUITests/AscendFlow/testUnreadableJournal -only-testing:AscendUITests/AscendFlow/testPracticeLinkAfterMove -only-testing:AscendUITests/AscendFlow/testColdRoutes -only-testing:AscendUITests/AscendFlow/testToday test-without-building
```

## Macierz A–I

Połączono przejścia ręczne, automatyzację UI oraz testy modelu. Żaden wynik częściowy nie jest pełnym odbiorem ręcznym.

| Scenariusz | Stan | Faktyczny zakres |
|---|---|---|
| A Nowy profil | PASS | W kilku izolowanych sesjach. testFreshSimulator sprawdza ponowny start z zapisanym krokiem i cofnięcie, testAtlas i testEditorial obejmują Odkrywaj oraz kursy |
| B Profil 2.2.1 | PARTIAL | Stały JSON i restart procesów macOS. Odczyt kursów, archiwalnych odniesień, postępu i XP. Nie otwarto kompletnego profilu 2.2.1 z historycznym Keychain i kamerą w jednym przebiegu UI |
| C Uszkodzenie | PASS | Próby modelu z identycznością bajtów w osobnym procesie. Błędny typ w UI, zachowanie szkicu i komunikatu po restarcie |
| D Atlas | PASS | Drzewo, śledzenie, oba powroty, porównanie ramki węzła przed i po, wyszukiwanie, gesty i zmiany kart. Filtr logów swiftui-final.log nie znalazł konfliktu w oknie końcowych prób |
| E Plan | PASS | Model sprawdza powtórzenie, oba kierunki przeniesienia, cofnięcie i XP. UI potwierdza zmianę terminu, wykonanie, powrót i restart |
| F Offline | NOT VERIFIED | Nie stwierdzono możliwości niezależnego odłączenia sieci symulatora przez dostępne polecenia. Nie zmieniano sieci hosta. Lokalne dane nie są dowodem testu bez sieci |
| G Szkic | PASS | testExternalRoutesAndDraft otwiera dwa linki, anuluje odrzucenie, sprawdza zawartość, zapisuje i trafia do sales3. Pozostałe formularze nie mają identycznego pełnego przebiegu |
| H Widżety | PARTIAL | Stany, linki, odmowa i ponowienie w Swift. Podgląd w aplikacji i testy rzeczywistych adresów. NOT VERIFIED dla renderu na SpringBoard, akcji systemowego widżetu i równoczesnej pracy dwóch klientów Keychain |
| I Dostępność | PARTIAL | Na największej czcionce ostrzeżenie nachodziło na nagłówek. Po wydzieleniu miejsca nad kartami potwierdzono czytelny komunikat i przycisk na ekranie dnia i w edytorze. W drzewie dostępności są nazwy, przycisk i journal-warning. W istniejącym formularzu przycięta podpowiedź tytułu, na ekranie dnia wąski przycisk Dostosuj. Bez pełnego odsłuchu VoiceOver |

W verification.xcresult przeszło 6/6 testów bez pominięć. testColdRoutes otworzył po zakończeniu procesu kolejno kurs, praktykę, Dzisiaj i temat, a następnie sprawdził stan ćwiczenia przez url Dzisiaj. Przeszły też testExternalRoutesAndDraft, testFreshSimulator, testPracticeLinkAfterMove, testToday i testUnreadableJournal. Nie sprawdzono iloczynu wszystkich tras i wszystkich rodzajów arkuszy.

Dodatkowa ręczna kontrola przy accessibility-extra-extra-extra-large ujawniła nakładanie się tekstów. Porównanie large-before.png, large.png, editor-large.png, large-ui i large2.log. Przywrócono rozmiar large. Po poprawce kontenera ostrzeżenia ponowiono Debug i Release (warning i release6). W warning.xcresult przeszły testFreshSimulator i testUnreadableJournal. W teście szkicu pierwszy dotyk nie aktywował pola. Nagranie potwierdziło brak klawiatury przed wpisywaniem. Dodano sprawdzenie dostępności pola i ponowne dotknięcie przy braku klawiatury.

```bash
xcodebuild "${common[@]}" -resultBundlePath "$Q/warning.xcresult" -jobs 2 -only-testing:AscendUITests/AscendFlow/testUnreadableJournal -only-testing:AscendUITests/AscendFlow/testFreshSimulator -only-testing:AscendUITests/AscendFlow/testExternalRoutesAndDraft test
xcodebuild "${common[@]}" -resultBundlePath "$Q/release6.xcresult" -jobs 1 -configuration Release CODE_SIGNING_ALLOWED=NO build
xcodebuild "${common[@]}" -resultBundlePath "$Q/focusRetry.xcresult" -only-testing:AscendUITests/AscendFlow/testExternalRoutesAndDraft test
```

focusRetry.xcresult potwierdza testExternalRoutesAndDraft 1/1 po synchronizacji z polem. Łącznie 14 różnych scenariuszy UI ma PASS w ostatniej próbie każdego z nich. Nie było jednego przebiegu 14/14 na identycznym buildzie. Dodatkowo na włączonym systemowym Reduce Motion sprawdzono przejście od widoku całej mapy przez Karierę i ascend://topic/1 do powrotu na tę samą gałąź (reduce-map.png, reduce-topic.png, reduce-open.png, reduce-return.png). Kontrola dotyczyła funkcjonalności przejścia, bez pomiaru czasu animacji.

## Otwarte ryzyka

- P0 i P1. Brak potwierdzonego otwartego błędu tej klasy w zbadanym zakresie. Nie jest to odbiór wydania.
- P2. Domknąć rzeczywiste akcje widżetu i współdzielenie Keychain, izolowany offline, pełną sesję na starszym profilu, odsłuch VoiceOver i testy przy dużym tekście. Pozostaje ograniczenie asynchronicznego zapisu UserDefaults. Szkic w pamięci może zniknąć po zakończeniu procesu.
- P3. Sprawdzić zawijanie Dostosuj i przycięcie podpowiedzi nazwy przy maksymalnym rozmiarze tekstu.

READY WITH LIMITATIONS. Przed 07 potwierdzić decyzję 01. Zachować bazę testów 03–06 i 08, przed odbiorem 14 powtórzyć całą serię na jednym buildzie.

Po próbie przywrócono w instancji QA rozmiar large oraz ReduceMotionEnabled=false i wyłączono tę instancję. Końcowy przegląd git status, git diff --stat i git diff --check obejmował także kontrolę nowych plików. Bez zmian projektu Xcode, podpisu i uprawnień. Zmiany pozostają lokalne.
