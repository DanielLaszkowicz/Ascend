# Ascend 2.2.1 · stabilizacja Atlasu

Punktem wyjścia była czysta lokalna gałąź main z tagiem v2.2.0, commit 15983e9. Zmiany dotyczą środkowej zakładki. Pozostawiono SwiftUI, osadzony widok UIKit, Core Graphics, schemat Ascend i istniejące modele. Ustawienia projektu, minimalny iOS, podpisywanie, widget, identyfikatory kursów, treść kursów, XP i sposób zapisu postępów pozostały bez zmian.

[Galeria z symulatora](Atlas221/index.html) · [Nagranie](Atlas221/Atlas.mp4) · [Kamera i gesty](ATLAS_SEMANTIC_ZOOM.md) · [Audyt grafik](ATLAS_ILLUSTRATIONS.md)

## Diagnoza i poprawki

Nie udało się odnaleźć pliku ScreenRecording_12-24-2026 21-29-05_1.mp4 ani nowej makiety trzech poziomów. Punktem odniesienia były opis scenariuszy, lokalne nagranie i zrzuty 2.2.0, bieżące ekrany aplikacji oraz kod. Przyczyny techniczne wynikają z audytu kodu i własnych prób.

| Problem | Przyczyna w 2.2.0 | Zmiana |
|---|---|---|
| 01. Obcięte krańce mapy | Stała skala startowa i osobne odliczanie wysokości panelu | Dopasowanie do obwiedni wszystkich punktów w rzeczywistym płótnie |
| 02. Zmiana orientacji podczas gestu | Przesuwanie punktów wraz ze skalą i dobór węzła przy rozpoczęciu gestu | Stały świat, jedna projekcja i środek palców wyznaczony względem kamery startowej |
| 03. Podkategorie na brzegu | Kadr zależał od położenia nakładki | Panel w osobnym wierszu, marginesy grafik, osobne dopasowanie grupy |
| 04. Puste pole | Ograniczenia ruchu słabo powiązane z treścią | Granice zależne od obszaru, widoczności i skali, wygaszenie wychylenia |
| 05. Przenikanie warstw | Jednoczesna podmiana grafik i położenia | Jeden obiekt na ID, osobne progi symboli, ilustracji i etykiet. Pozostałe punkty obszaru gasną później, aby środek przejścia nie był pusty |
| 06. Osierocony temat | Wybrany temat pozostawał szczegółowo wyróżniony po oddaleniu | Narożniki tylko w zbliżeniu. Na całej mapie zostaje wskazówka dotycząca dziedziny |
| 07. Inny tytuł niż wybór | Niezależne identyfikatory dziedziny, gałęzi i tematu, alternatywny tytuł ścieżki | Jeden identyfikator wyboru, wspólne rozstrzygnięcie dla panelu i akcji. Ścieżka dostępna z listy obszaru |
| 08. Kolizje | Sąsiedzi i etykiety dostawały miejsce niezależnie | Pierwszeństwo wyboru, obwiednie, pomijanie kolidujących podpisów i powtórek motywów |
| 09. Małe ikony | Nierówne przezroczyste marginesy i małe symbole | Korekta rozmiarów po audycie plików, symbole w polach 36 pt w pełnym widoku obszaru, cele dotyku co najmniej 44 pt przed przycięciem przez krawędź |
| 10. Nieczytelne relacje | Zagęszczenie linii i przechodzenie za pierwszym rzędem | Linie hierarchii, wyróżniona droga, przerywane powiązania z grafu i przejście między symbolami |

## Stan i koszty

Wybór przechowuje SkillCamera. Panel wykorzystuje jego projekcję dla aktualnej skali. Zmiana filtra może usunąć niedostępny wybór. Wyszukiwarka przywraca potrzebną dziedzinę. UserDefaults przechowuje stan mapy v2 po zakończeniu interakcji. Przy pierwszym odczycie v1 aplikacja odzyskuje identyfikatory i filtry oraz ponownie kadruje wskazany element. Stare przesunięcie pochodziło z innego układu współrzędnych. Uszkodzony stan prowadzi do całości.

Zadania, ćwiczenia i czytanie nadal korzystają z Journal i ProgressData. Liczbę minut w panelu wyznacza suma długości przypisanych kursów. Temat bez kursu pokazuje dostępny rodzaj aktywności. Nie ma sztucznego mianownika 0 ani zastępowania kursu innym.

Geometria i sąsiedztwo powstają raz. Rysowanie odrzuca elementy poza otoczeniem ekranu. Położenie palców nie trafia do SwiftUI w każdej klatce. Osobny CADisplayLink działa wyłącznie w trakcie animacji. Gest odłącza go natychmiast. Opuszczenie zakładki zatrzymuje animację i zadanie przygotowania grafik. Symbole i napisy korzystają z lokalnego bufora, ilustracje z istniejącego EditorialStore. Po ostrzeżeniu o pamięci lokalne bufory są opróżniane. Widok listy stanowi alternatywę dla gestów. Punkty dekoracyjne nie są przyciskami VoiceOver.

## Pliki

- App/SkillCamera.swift zawiera transformacje, geometrię, granice i interpretację wyboru.
- App/SkillMap.swift obsługuje dotyk, animację, linie, grafiki, podpisy i elementy dostępności.
- App/SkillAtlas.swift i App/SkillDetail.swift obsługują panel, zapis, wyszukiwanie i przejście do ścieżki.
- App/Skills.swift zawiera poprawione przypisania motywów.
- Tests/AtlasTests.swift i UITests/AscendFlow.swift chronią geometrię i przepływ przez aplikację.
- Dokumentację uzupełniają ATLAS_ARCHITECTURE.md, ATLAS_SEMANTIC_ZOOM.md, ATLAS_ILLUSTRATIONS.md i materiały Atlas221 poza pakietem aplikacji.

## Kontrola wersji

- W Xcode zbudowano konfigurację Debug schematu Ascend dla symulatora i urządzenia iOS. Weryfikacja `codesign --verify --deep --strict` podpisanego pakietu zakończyła się powodzeniem. W logu narzędzia AppIntents jest ostrzeżenie o pominięciu metadanych. Projekt nie korzysta z tego frameworka.
- Skrypty check-atlas, check-art, check-learning i check-planner w Tests przeszły. Graf zawiera 94 węzły, 74 tematy końcowe i 107 unikalnych relacji dodatkowych. Testy sprawdziły powiązania 78 tematów programu, 234 misji i 30 kursów. Sprawdzono zmianę skali w obu kierunkach z 20 punktów, w tym przy krawędziach, obie transformacje, granice, powtarzalność geometrii, kolizje w docelowych kadrach, poziomy szczegółowości, nieaktualne ID, migrację i zliczanie postępów.
- Symulator iPhone 16 Pro Max, iOS 27.3, pion. testAtlas i testPinchOnAtlas przeszły razem. W pierwszym teście zmieniono pozycję czytania sales7 z poziomu Atlasu, potwierdzono trzeci rozdział w Odkrywaj oraz identyczną ramkę Obiekcji cenowych po powrocie. Przetestowano też wyszukiwanie, warstwy, zaplanowanie praktyki, oznaczenie wykonania w Dzisiaj, powrót z zadania i restart. Drugi test oddala widok ceny i sprawdza widoczność Komunikacji oraz ponowne kadrowanie. Te dwa testy poprzedzają ostatnią optymalizację ładowania miniatur.
- Pierwsze nagranie odsłoniło pusty kadr po oddaleniu Odpoczynku. Pierwszy test interfejsu przechodził mimo tej usterki. Dodano sprawdzenie liczby dostępnych obiektów na ekranie pośrednim i osobno sprawdzenie ciągłości widoczności. Podczas kolejnej próby przy równoczesnym rozruchu drugiego symulatora asercja tytułu Planu treningu wyprzedziła aktualizację interfejsu. Nagranie pokazało właściwy panel dopiero po długim przestoju. Ostatni przebieg czeka na oczekiwaną nazwę i nie uruchamia równocześnie innego symulatora.
- Podczas rejestracji Time Profiler XCTest próbował wykonać kolejny gest względem elementu o pustej ramce. W rendererze elementy VoiceOver dostają teraz stabilną tożsamość w kolejnych kadrach. Test sprawdza widoczność i skończone współrzędne przed każdym gestem. Pozostawia też 220 ms na zakończenie ograniczenia ruchu przy krawędzi. To inny scenariusz niż nieprzerwana seria bez przerw.
- Na krótszym ekranie pierwszy pomiar ujawnił przycięcie ilustracji i nadmierne pomniejszenie symboli. Dolna granica skali obszaru wynosi teraz 0,53. Przy niewystarczającej wysokości dostęp do dolnego rzędu wymaga przesunięcia mapy. Test geometrii sprawdza górną krawędź i dostęp do dolnego rzędu dla każdej dziedziny na płótnie 375 × 410 pt.

- testAtlasPolish w ostatniej wersji przeszedł w 297,955 s bez błędów. Wykonano 23 gesty dwoma palcami, w tym 20 kolejnych, pięć dziedzin, Odpoczynek, Plan treningu, Proporcje, dwa cykle przełączeń kart i powrót z tła. Sprawdzono nazwy paneli i nawigację. Punkty przy krawędziach zweryfikowano matematycznie. Seria 20 rzeczywistych gestów w symulatorze celowała w Karierę.
- Wszystkie dziesięć zrzutów pochodzi z ostatniego pełnego przebiegu testAtlasPolish na 16 Pro Max przed korektą celownika dla krótkich ekranów. Nagranie 19 s pochodzi z poprzedniego przebiegu na tym samym modelu, po poprawieniu pośredniego kadru, przed stabilizacją elementów dostępności i dopasowaniem do krótszych ekranów. Zweryfikowano materiał wizualnie. W widokach automatycznie dopasowanych pięć dziedzin i ich gałęzie mieszczą się między nagłówkiem a panelem. W ręcznym przybliżeniu część symboli może wyjść za krawędź kadru, a podpis gałęzi może zostać wygaszony przy kolizji.

Na dodatkowym symulatorze SE po poprawce kadrowania widać było czytelne podkategorie i pełną główną ilustrację, ale celownik przykrywał jeden symbol. Zmieniono jego położenie tylko dla płótna niższego niż 525 pt. Na 16 Pro Max testPinchOnAtlas ponownie przeszedł po zmianie sposobu osadzenia celownika. Ostatnia próba instalacji na SE utknęła przy wysokim obciążeniu Maca. Test przerwano i wyłączono symulatory. Końcowej pozycji na SE nie potwierdzono zrzutem. Test matematyczny na płótnie 375 × 410 pt wykrył jeszcze drobną kolizję przy pierwszej korekcie. Po przeniesieniu środka celownika na 40% wysokości w krótkich kadrach test dla pięciu dziedzin, check-atlas oraz kompilacja z weryfikacją podpisu przeszły. Na płótnie 440 × 626 pt przesunięcie wynosi zero.

## Pomiary w symulatorze

MacBook Air M1, 8 GB RAM, iPhone 16 Pro Max, iOS 27.3, Debug, testAtlasPolish. Próbki całego procesu Ascend odczytano przez ps w odstępach około sekundy. Podczas testu pamięć rezydentna zmieniała się znacznie również przy braku interakcji. System był obciążony. Różnicy między wierszami nie da się wiarygodnie przypisać samemu Atlasowi ani potwierdzić progu 40 MB.

| Okno | RSS procesu | CPU |
|---|---:|---|
| Dzisiaj, ostatni odczyt przed nagrywaniem | 234,2 MiB | 1,0% |
| Seria 20 gestów i pięć dziedzin | 153,9–238,6 MiB | mediana 38,6% |
| Mapa bez dotyku przez 20 s, 22.26.40–22.26.59 | 201,5 → 80,0 MiB | mediana 0,0%, przyrost czasu CPU ok. 0,01 s |
| Pierwsze sześć próbek po przejściu do Dzisiaj | 173,8 → 136,5 MiB | 0,0% we wszystkich sześciu |

[Odczyty procesu](Atlas221/pomiar4.csv) zawierają ostatni znacznik testu. Trzy wiersze po 22.27.00 opisane jeszcze jako MEASURE_IDLE obejmują zmianę zakładki. Po sześciu odczytach MEASURE_HIDDEN test ponownie zaczął poruszać się między zakładkami.

W oddzielnej próbie przed poprawką tożsamości elementów dostępności zarejestrowano [14 czasów rysowania](Atlas221/rysowanie-proba3.csv) podczas wejścia w Karierę i zbliżenia ceny. Mediana wyniosła 1,915 ms, maksimum 11,71 ms. W poprzednim przebiegu, przed przygotowywaniem mniejszych miniatur, maksimum w podobnej krótkiej próbce wynosiło 55,42 ms. Obciążenie hosta było zmienne. Ostatni test nie zwrócił wartości przez pole diagnostyczne przycisku ceny. Podane czasy pochodzą z wcześniejszego pomiaru. To czas wykonania draw w symulatorze. Nie mierzono czasu GPU, klatek wyświetlonych na sekundę ani zużycia baterii.


## Ograniczenia pomiarów

Sesje Instruments uruchamiano wyłącznie dla procesu Ascend w symulatorze. W dziewięciosekundowym śladzie Time Profiler z serii gestów znaleziono 4508 próbek procesu, w tym 4270 na głównym wątku. W 472 próbkach stos zawierał SkillMap.draw, w 147 visibleGlyphs, w 133 connections i w 104 paint. Stosy zagnieżdżają się. Tych liczb nie należy sumować. Przebieg pochodzi sprzed ostatniej zmiany identyfikacji elementów VoiceOver. Narzędzie zgłosiło również jedną tabelę bez źródła danych. Podane liczby pochodzą z dostępnej tabeli time-profile.

W śladach Allocations i Leaks udało się zarejestrować sześć sekund spoczynku. Eksport xctrace nie udostępnił tabel pozwalających wiarygodnie przypisać alokacje lub wycieki do mapy. W osobnym odczycie narzędzie leaks zgłosiło pojedynczy blok 32 B. Powtórzenie z dwoma świeżo uruchomionymi procesami w końcowej kompilacji wykazało po jednym bloku 32 B zarówno na Dzisiaj (100 593 alokacje, 14 591 KB), jak i w Atlasie (153 323 alokacje, 16 992 KB). Wynik powtarza się bez wchodzenia na mapę. Ograniczona widoczność procesu uniemożliwiła ustalenie właściciela bloku. Szablony Animation Hitches i SwiftUI przerwały nagrywanie z komunikatem o braku obsługi instrumentu Hitches w symulatorze.

## Jak sprawdzić na telefonie

1. Otwórz Ascend.xcodeproj na Macu, wybierz schemat Ascend i podłączonego iPhone’a 16 Pro Max. Uruchom przez ⌘R z obecnym podpisem, bez odinstalowywania poprzedniej wersji.
2. Przy pierwszym wejściu sprawdź zachowanie wcześniej wybranego tematu, filtrów i postępu. Przytrzymaj celownik i wybierz „Cała mapa”. Wszystkie pięć dziedzin powinno być czytelne.
3. Stuknij Karierę i w trakcie dojazdu przeciągnij jednym palcem, dołóż drugi i zmień skalę. Sprawdź zachowanie obrazu spod palców, również przy brzegu. Zakończ na skali pośredniej i dotknij innego węzła.
4. Przejdź przez Forma → Regeneracja → Odpoczynek. Oddal, wróć do całości i otwórz Karierę. Powtórz dla Trening → Plan treningu i Styl → Fundamenty → Proporcje. Sprawdź, czy tytuł, ilustracja i treść otwierana strzałką wskazują ten sam element.
5. Otwórz kurs, zmień rozdział i porównaj z Odkrywaj. Wróć do Atlasu, sprawdź kadr i wypróbuj listę z VoiceOver, większym tekstem i ograniczeniem ruchu.
6. W Instruments sprawdź Animation Hitches, SwiftUI, Allocations i Leaks na urządzeniu od ekranu Dzisiaj przez 20 gestów, pięć dziedzin, 20 sekund postoju i powrót do Dzisiaj. Powtórz cykl po rozgrzaniu pamięci podręcznej.

Weryfikacja fizyczna, ręczne sprawdzenie przerwania animacji w dokładnym momencie, szybkie wielokrotne dotknięcia, pełny odsłuch VoiceOver, duży tekst oraz celowe usunięcie grafiki z pakietu pozostają niepotwierdzone. Nie wykonywano pełnego zestawu testów interfejsu innych zakładek. Materiały testowe pochodzą z odrębnych profili symulatora.
