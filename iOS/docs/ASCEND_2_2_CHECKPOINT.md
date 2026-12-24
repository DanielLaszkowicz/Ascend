# Ascend 2.2 · Interactive Skill Atlas

Punkt wyjścia to 1b108cc na main. Zakres obejmuje natywną zakładkę Ascend, jej połączenie z nauką i planem dnia oraz testy na iPhonie 16 Pro Max w pionie. Numer 2.2 identyfikuje wersję projektu w Git. Identyfikator aplikacji, dane podpisu i numer paczki Xcode pozostały bez zmian.

[Galeria](Atlas/index.html) · [Nagranie MP4](Atlas/QA/Atlas.mp4) · [Architektura i lista plików](ATLAS_ARCHITECTURE.md) · [Postęp prac](ASCEND_2_2_PROGRESS.md)

## Co działa

Jedno płótno Core Graphics w UIKit, osadzone w SwiftUI, zastąpiło Summit. Obsługuje przesuwanie, zmianę skali, podwójne stuknięcie, przerwanie lotu gestem, centrowanie, zapamiętanie kadru i przejście do listy. Z poziomu obszaru można wejść do programu Academy, z kompetencji do materiałów, ćwiczeń lub misji. Zapis zadania korzysta z istniejącego edytora. Wyszukiwanie toleruje brak polskich znaków. Tryb ograniczenia ruchu pomija loty kamery. Widok listy udostępnia pełne tytuły i tekst systemowy.

| Zawartość | Liczba |
|---|---:|
| Obszary | 5 |
| Gałęzie | 15 |
| Kompetencje, podumiejętności i etapy | 74 |
| Węzły razem | 94 |
| Relacje tematyczne wyłącznie między kompetencjami | 96 |
| Wszystkie unikalne pary tematyczne | 107 |
| Relacje hierarchii | 89 |
| Ścieżki Academy | 5 |
| Różne kursy i przypisane im ćwiczenia | 30 i 30 |
| Tematy i kroki poprzedniego programu | 78 i 234 |
| Wykorzystane identyfikatory ilustracji | 59 |

45 kompetencji ma bezpośrednio przypisane kursy, 25 kolejnych korzysta z samych tematów programu. Cztery są pojęciami mapy z opisem, relacjami i opcją własnej praktyki. Nie wprowadzono fikcyjnych materiałów. Ponowne użycie ilustracji jest celowe. Wśród przypisanych 59 motywów 56 pochodzi z poprzedniej biblioteki, a trzy przygotowano dla tej wersji. Wszystkie ID mają zasoby. Nie każdy węzeł ma rysunek na wyłączność.

## Kontrola wersji

- bash iOS/Tests/check-learning.sh sprawdził 30 kursów, 98 pytań, 688 bloków i 31 krótkich lektur.
- bash iOS/Tests/check-planner.sh sprawdził wcześniejsze zapisy, ćwiczenia, planowanie, wyjątki dat i priorytety.
- bash iOS/Tests/check-art.sh sprawdził dotychczasowy katalog 74 motywów.
- bash iOS/Tests/check-atlas.sh sprawdził graf, mapowanie materiałów, integralność ilustracji, stan kamery, ciągłość interpolacji, obszary dotyku, odstępy w widoku szczegółowym, filtry, zgodność starszego zapisu i brak podwójnego zaliczania.
- AscendFlow.testAtlas obejmuje przejście do kursu i z powrotem, wyszukanie „sprzedaz”, warstwy, planowanie, wykonanie ćwiczenia, powrót z zadania i odtworzenie wyboru po ponownym uruchomieniu. AscendFlow.testPinchOnAtlas sprawdza oddalenie i centrowanie. Początkowa próba wykonania gestu na całym oknie objęła pasek zakładek i przełączyła ekran. Gest wydzielono do testu ograniczonego do środkowego węzła.
- Zbudowano konfigurację Debug Xcode dla symulatora i generic iOS. Sprawdzenie codesign --verify --deep --strict objęło aplikację z rozszerzeniem. Nie instalowano jej na fizycznym telefonie.

## Ograniczenia i 2.2.1

Nie było trzech wskazanych PNG, więc porównanie w [raporcie wizualnym](ATLAS_VISUAL_QA.md) opiera się na opisach. Wersja 2.2 nie obejmuje dziennika doświadczeń. Pierwsze wydanie obsługuje pięć stałych regionów i trzy gałęzie w każdym. Część etykiet na oddaleniu jest mała, a przy ręcznym przybliżaniu fragment grafu może wyjść poza kadr. Celownik przywraca środek. Brak pełnego audytu VoiceOver, wszystkich rozmiarów tekstu i wszystkich możliwych przejść między węzłami.

W 2.2.1 w pierwszej kolejności warto wykonać profilowanie na urządzeniu w Instruments, następnie porównanie z trzema oryginalnymi makietami i przegląd obszarów dotyku z włączonym VoiceOver. Przed rozbudową katalogu warto dodać automatyczny podział dużych gałęzi na grupy.

[Graf i reguły dodawania treści](ATLAS_GRAPH_SCHEMA.md) · [Kamera i geometria](ATLAS_SEMANTIC_ZOOM.md) · [Ilustracje](ATLAS_ILLUSTRATIONS.md) · [Reguły postępu i migracja](ATLAS_PROGRESS.md)
