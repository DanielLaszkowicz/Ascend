# Procedura prób wydania

## Zakres i model

Uruchamiaj z katalogu repo. Ustal BASE jako uzgodniony punkt sprzed zmiany i potwierdź go przez git log. Gdy zmiany są wyłącznie robocze, porównaj je z HEAD. Obejrzyj też bezpiecznie pliki nieśledzone.

```sh
git status --short --branch
git log -5 --oneline --decorate
git diff --check
git diff --cached --check
git diff
git diff --cached
git diff "${BASE:?ustal bazę}"...HEAD
ls -l iOS/Tests/check-*.sh
```

Odczytaj każdy skrypt przed wykonaniem. Uruchom po kolei i zapisz kod wyjścia każdego. Gdy ścieżka się zmieniła, znajdź aktualny odpowiednik. Nie uznawaj braku testu za sukces.

```sh
bash iOS/Tests/check-learning.sh
bash iOS/Tests/check-planner.sh
bash iOS/Tests/check-art.sh
bash iOS/Tests/check-atlas.sh
```

## Symulator

```sh
xcodebuild -version
xcodebuild -list -json -project iOS/Ascend.xcodeproj
xcrun simctl list devices available
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -showdestinations
```

Wybierz UDID dostępnego testowego iPhone’a 16 Pro Max, zapisz go w SIM_ID. Sprawdź docelowy system i nazwę. Przy innym domyślnym zestawie narzędzi ustaw DEVELOPER_DIR dla bieżącego procesu na potwierdzony katalog Contents/Developer pełnego Xcode. Nie zmieniaj globalnych ustawień.

Sprawdź metody i izolację w `iOS/UITests/AscendFlow.swift`. Poniższa próba celowo pomija testFreshSimulator, który wymaga czystego symulatora. Nigdy nie kasuj używanego profilu. Wybierz adekwatne metody, uruchamiaj sekwencyjnie. Zmodyfikuj listę w poleceniu, aby objąć zmienione funkcje.

```sh
QA=$(mktemp -d)
DEST="platform=iOS Simulator,id=${SIM_ID:?wybierz iPhone 16 Pro Max}"
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -configuration Debug \
  -destination "$DEST" -derivedDataPath "$QA/dd" build
xcodebuild -project iOS/Ascend.xcodeproj -scheme Ascend -configuration Debug \
  -destination "$DEST" -derivedDataPath "$QA/dd" -parallel-testing-enabled NO \
  -only-testing:AscendUITests/AscendFlow/testAtlas \
  -only-testing:AscendUITests/AscendFlow/testPinchOnAtlas \
  -only-testing:AscendUITests/AscendFlow/testAtlasPolish \
  -only-testing:AscendUITests/AscendFlow/testReadStatus \
  -only-testing:AscendUITests/AscendFlow/testRoutineDay \
  -resultBundlePath "$QA/flow.xcresult" test
xcrun xcresulttool get test-results summary --path "$QA/flow.xcresult"
```

Przy problemach rozdziel przypadki i nadaj wynikom osobne ścieżki. Sprawdź selektory i załączniki. Dla kart rozważ testEditorial i testCategories, dla dnia testToday i testPolish. Sprawdź obsługę ASCEND_TEST_SESSION i ASCEND_DAY_PREVIEW. Dla wznowienia użyj tego samego identyfikatora testowego oraz danych, których uruchomienie nie nadpisuje.

## Dowody działania

| Próba | Oczekiwany rezultat |
| --- | --- |
| Atlas → kurs → praktyka → plan dnia | Właściwy kurs i jedna praktyka, zachowane powiązanie i właściwa data |
| Ukończ → cofnij → otwórz ponownie | Stan spójny między ekranami, brak drugiej nagrody i duplikatu zadania |
| Przejdź na kolejną datę i wróć | Wpisy na właściwych dniach, historia zachowana. Użyj dat testowych bez zmiany zegara systemowego |
| Wersja A → B i ponowny start | Właściwy rozdział, postęp, archiwum prób i plan. [Procedura migracji](../../alexandria-course-editor/references/redakcja.md) |
| Dostępność i praca offline | Otwórz lokalny kurs i powróć bez sieci w izolowanej próbie. Sprawdź duży tekst, VoiceOver, Reduce Motion i obszary dotyku |
| Wydajność | Porównaj zmianę na tej samej trasie, np. czas wejścia do czytnika, przewijanie, klatki i pamięć mapy. Podaj metodę i pomiary |

Raportuj każdy wynik jako „próba | polecenie lub kroki | oczekiwane | obserwowane | status | dowód | ryzyko”. Nie przypisuj testowi pełnego przepływu na podstawie samej nazwy. Wskaż brakujące kroki oraz decyzję o gotowości.
