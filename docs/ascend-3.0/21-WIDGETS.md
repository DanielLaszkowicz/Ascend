# Widżety • decyzje dla iOS 17

Stan odczytany ze źródeł. [Rejestr rodzin](../../iOS/Widgets/Widgets.swift), [widok i trasy](../../iOS/Shared/Dashboard.swift), [odbiornik](../../iOS/App/Ascend.swift). Wersja Scriptable w README to osobny produkt. Brak potwierdzenia renderu SpringBoard, VoiceOver i zapisu na podpisanym telefonie.

|Dzisiaj w rozszerzeniu|Rodziny|Działanie|Kierunek 3.x|
|---|---|---|---|
|Plan dnia|medium, large, accessoryRectangular|Do trzech przycisków misji w Home. Duży dodaje XP i tydzień. Prostokąt otwiera temat pierwszej niewykonanej misji lub Dzisiaj.|Najpierw zmień podpis na „Misje”. Dopiero po wspólnej projekcji użyj „Plan dnia”.|
|Poziom i XP|small, accessoryCircular|Poziom i część kolejnej setki XP, dotknięcie prowadzi do Dzisiaj.|Zachowaj istniejący kind. Dla nowego wariantu koło ukończonych zadań z opisem „2 z 3”.|
|Aktywna misja|small, medium|Temat i krok, otwarcie tematu lub Dzisiaj.|Zostaw jeden priorytet. Dodaj osobny skrót wznowienia lekcji po obsłużeniu trasy.|

## Problemy do odtworzenia

- P1, spójność. [Snapshot.rows](../../iOS/Shared/Dashboard.swift#L10) korzysta z [ProgressData.tasks](../../iOS/Shared/Plan.swift#L70). Własne zadanie z [Today](../../iOS/App/Today.swift#L172) należy do dziennika. „Wszystko gotowe” może paść przy niezrealizowanym planie. Doraźnie „Brak misji”, potem jedna projekcja z jawnym zakresem licznika. Testuj dzień z samą rutyną.
- P2, trasa. [Dashboard.swift 84–91](../../iOS/Shared/Dashboard.swift#L84) przy braku celu sugeruje otwarcie mapy, ale destination zwraca ascend://today. Zmień tekst na „Otwórz Dzisiaj” i sprawdź start na zimno i na otwartej karcie.
- P2, ergonomia. Dashboard 58–66 dopuszcza minimum 26 pt na medium i jedną linię. Ryzyko pomyłki przy sąsiednich przyciskach. Zachowaj etykietę „Zalicz” lub „Cofnij”. Sprawdź dwa wyższe wiersze z różnymi długimi tytułami i przejście „Pozostałe”. Nie zakładaj, że minimum w kodzie jest zmierzoną powierzchnią.
- P2, brak aktualności. [Action.swift](../../iOS/Shared/Action.swift#L17) zwraca wynik także po odrzuceniu starego dnia przez [checkFromWidget](../../iOS/Shared/Plan.swift#L200). Odśwież bez przyznania XP i pokaż aktualny dzień. Rozróżnij odrzucenie i błąd zapisu.

## Makieta treści • fikcyjny dzień

|Rodzina|Hierarchia od góry|Akcja i powrót|
|---|---|---|
|Small A / B / C|„Priorytet · 5 min / Zapisz pytanie” albo „Lekcja 2 / Słuchanie / 4 min” albo „Dzisiaj / 2 z 3 / Ostatni krok”|Jeden cel na wariant. Zadanie, czytnik lub dzień. Wstecz do sekcji nadrzędnej.|
|Medium|„Wtorek · 2 z 4”, dwa najbliższe zadania z polem wykonania, „Wznów · 4 min”|Tylko sprawdzone misje mają operację w miejscu. Reszta otwiera aplikację. Przy dużym tekście jeden wiersz i licznik.|
|Large|„Dzisiaj · 2 z 4”, cel tygodnia, trzy zadania, „Wznów słuchanie”, siedem dni opisanych też słownie|Oddziel otwarcie od zaliczenia. Po wykonaniu zostaw możliwość cofnięcia.|
|Blokada|Prostokąt „Następna misja” lub „Wznów lekcję”, okrąg „2/4”, przyszły inline „Otwórz plan”|Wyłącznie wejście. Neutralny tekst przy ukryciu, bez nazw zdrowotnych.|

Zachowaj typografię systemową, symbol i tekst obok koloru, marginesy rodziny oraz usuwalne tło. Sprawdź jednobarwność i StandBy zgodnie z [HIG](https://developer.apple.com/design/human-interface-guidelines/widgets). Rama telefonu 440 × 956 nie określa wielkości widgetu.

## Kontrakt synchronizacji

Dzisiaj [ClockProvider](../../iOS/Widgets/Widgets.swift#L13) produkuje jeden wpis i prosi o następny po 30 minutach albo o północy, zależnie co wcześniej. [WidgetKit](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date) dla często oglądanej instancji opisuje typowo 40–70 odświeżeń w dynamicznym oknie 24 h. To nie gwarancja. Północ zabezpiecz osobnym wpisem „Otwórz dzisiejszy plan”, bez akcji z poprzedniego dnia. Po zmianie żądaj przeładowania zależnych rodzajów.

Dziś [Disk.run](../../iOS/Shared/Plan.swift#L132) również przy odczycie może zamrozić agendę i zapisać rewizję. Docelowo aplikacja wylicza niewrażliwą migawkę (wersja, dzień lokalny, czas wyliczenia, ID, stan, dozwolona trasa). Rozszerzenie czyta ją bez generowania nowych zobowiązań. Brak wspólnej migawki oznacza skrót do aplikacji. Bez kopiowania dziennika do pęku kluczy.

Próby akceptacyjne na iPhonie 16 Pro Max po osobnej zgodzie na urządzenie. Sprawdź pierwsze odblokowanie, brak uprawnień, uszkodzony odczyt bez zerowania, dwukrotne wysłanie tej samej wartości, wyścig z aplikacją, zmianę strefy, północ, cofnięcie, usunięty temat i wygasłą sesję. Porównuj stan po ponownym odczycie obu procesów. Zmierz zwłokę oddzielnie od poprawności zapisu.

[Podgląd rodzin w dwóch kadrach](widgets.png) • [wersja HTML](widgets.html) • [symulacja przejścia 8](studio.html). To projekty zawartości po udostępnieniu wspólnej projekcji, bez weryfikacji wymiarów przez SpringBoard. W lock screen pokazywać liczbę i neutralny skrót, prywatny tytuł zastępować etykietą „Kolejna misja”. Nie zakładać obsługi wszystkich czterech wariantów jednocześnie.
