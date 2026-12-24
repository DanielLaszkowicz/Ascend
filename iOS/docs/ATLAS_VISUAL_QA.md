# Atlas 2.2 · weryfikacja wizualna

[Galeria 15 zrzutów i porównanie z opisem](Atlas/index.html) · [Nagranie interakcji](Atlas/QA/Atlas.mp4)

Symulator iPhone 16 Pro Max, pion, 1320 × 2868 px. Obrazy w kolumnie implementacji pochodzą z natywnej aplikacji. Brak plików „Ascend map at three zoom levels.png”, „Polish skill atlas, zoomed out.png” oraz „Graphite career map with pricing focus.png” wykluczył porównanie piksel w piksel. Przyjęto opis z rozdziałów 11–13.

| Wymagania referencyjne | Implementacja |
|---|---|
| 25% · Dwa obszary na górze, Kariera pośrodku, dwa obszary na dole. Wyróżnienie ostatniego wyboru | [Cała mapa z metką](Atlas/QA/01-atlas.png) oraz [bez wyboru](Atlas/QA/13-first-launch.png). Dolne środki na 81% zostawiają miejsce na końce gałęzi |
| 60% · Aktówka, mikrofon, waga, słuchawki, małe ramki oraz ścieżka edukacyjna | [Kariera](Atlas/QA/03-career.png). Wybrana metka na osobnej odnodze. Widok bez zaznaczenia jest na nagraniu |
| 100% · Metka z narożnikami w środku i cztery najbliższe relacje | [Obiekcje cenowe](Atlas/QA/05-price.png). Użyto trzech przypisanych kursów. Materiały sales7, sales5 i sales6 dotyczą ceny i przedstawiania wartości |

## Przegląd ruchu

Nagranie H.264 trwa 29,02 s. Zawiera wejście z Dzisiaj, wybór Kariery, przesunięcie, wejście do kompetencji, arkusz, czytnik, powrót i oddalenie. Sprawdzono próbki klatek i osobne zrzuty stanów pośrednich. Początkowo widać było nadmiar ilustracji przy 80%, zlewanie się symboli i załamania przewodów przy zaznaczeniu. Zmieniono progi zanikania, odsunięto trasę wzdłuż bocznego marginesu i skorygowano położenie podpisu. W przejściach boczne obszary są częściowo kadrowane, a mikrofon zmienia się w aktówkę. Przy 80% mogą być widoczne oba motywy. Nie zweryfikowano każdej klatki ani wszystkich kombinacji filtrów i dużego tekstu.

## Pomiary

Dwa wykonania XCUITest z nagrywaniem symulatora. Od początku lotu do Kariery do zatrzymania na kompetencji mierzono czas pracy draw w przebiegach z aktywnym CADisplayLink. Wartości w ms, 95. percentyl metodą najbliższej rangi.

| Przebieg | Próbki | Mediana | P95 | Maksimum |
|---|---:|---:|---:|---:|
| Przed przygotowaniem symboli | 29 | 2,48 | 20,05 | 217,81 |
| Po przygotowaniu symboli i buforowaniu geometrii | 39 | 1,68 | 6,09 | 15,01 |

To krótkie pomiary DEBUG. Wpływ mają obciążenie komputera i stan pamięci podręcznej. Nie mierzą odstępów między wyświetlonymi klatkami, czasu pracy GPU ani FPS na urządzeniu. Pomiary nie potwierdzają 60 lub 120 FPS.

## Odtwarzanie

W schemacie DEBUG na symulatorze ustaw argument -AtlasPreview oraz zmienne środowiskowe ASCEND_DAY_PREVIEW=Empty, ATLAS_NODE=price i ATLAS_ZOOM=0.25, 0.4, 0.6, 0.8 albo 1. Dla drugiej kompetencji użyj listen. ATLAS_SHEET obsługuje detail, search, layers, filter i progress. Zrzut postępu pochodzi z izolowanego scenariusza AllDone. Zwykłe uruchomienie przywraca prywatny kontekst i nie wybiera domyślnie metki.

[Surowe czasy rysowania w milisekundach](Atlas/draw-ms.csv). Nagranie i galeria pochodzą z iteracji po optymalizacji rysowania, przed ostatnią korektą odstępu etykiet podczas gestu. Korekta dotyczy skali poniżej 60%, gdy przestrzeń pod symbolem gałęzi jest zbyt mała na etykietę. Trzy główne skale zachowują swój układ.

[Kontrola odstępów po ostatniej zmianie](Atlas/QA/16-pinch.png) pokazuje kadr po oddaleniu dwoma palcami. W pośrednim układzie tytuł Sprzedaż znika, kiedy pod mikrofonem brakuje miejsca. Kotwica gestu pozostaje przy metce. Wspólny przebieg testAtlas i testPinchOnAtlas zakończył się wynikiem 2/2. Po zmianie odstępów ponowiono testPinchOnAtlas, check-atlas i kompilację z podpisem. Wszystkie trzy kontrole przeszły.
