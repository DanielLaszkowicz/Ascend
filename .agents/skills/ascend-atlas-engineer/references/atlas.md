# Graf, kamera i koszt renderowania

## Trzy oddzielne kontrole

- W `iOS/App/Skills.swift` porównaj SkillGraph.manifest i wynik parsowania. Wymagaj unikalnych ID i istniejących rodziców. Przejdź drzewo od wszystkich domen, zgłoś nieodwiedzone węzły i cykle na aktywnej ścieżce DFS. Sprawdź odwołania do kursów Academy, tematów i ilustracji.
- Dla links sprawdź końce, pętle do siebie i powtórzone pary. Wzajemne oraz okrężne skojarzenia są dopuszczalne. Nie usuwaj ich automatycznie.
- W `iOS/Shared/Plan.swift` oraz `iOS/Shared/base.json` sprawdź Topic.requires osobno. Wylistuj brakujące ID. Wykonaj sortowanie topologiczne i symuluj kolejne dostępne tematy od pustego postępu. Dla pozostałych podaj ścieżkę blokady. Sprawdź ready przy braku jednego wymogu, po ostatnim wymogu oraz po cofnięciu. Odtwórz starsze postępy syntetyczne. Sprawdź ukończone misje, powrót do istniejącej praktyki bez duplikacji i brak podwójnego naliczenia kursu. Sprawdź, co faktycznie pokrywa AtlasTests.swift.

## Próba porównawcza

1. Zanotuj rewizję, konfigurację, system, urządzenie lub symulator, stan termiczny jeśli dostępny i dane testowe. Użyj tej samej wersji środowiska po obu stronach. Ogrzej widok, mierz serię powtórzeń. Nie mieszaj wyników symulatora i telefonu.
2. Przesuń mapę i zbliż dwoma palcami poza środkiem. Porównaj punkt świata pod palcami przed i po, także przy zmianie poziomu szczegółów, ograniczeniu skali i przerwaniu animacji. Sprawdź zgodność trafienia z widoczną pozycją. Oddziel ograniczenie do granic świata od skoku kamery.
3. Wybierz węzeł → otwórz kurs → wróć → zmień kategorię → wróć na mapę. Sprawdź wybór, środek, skalę, filtr i oczekiwane przywracanie po ponownym wejściu. Obejrzyj testAtlas, testPinchOnAtlas i testAtlasPolish w AscendFlow.swift. [Uruchamianie testów](../../ascend-release-auditor/references/proby.md).
4. Na tej samej trasie porównaj opóźnione klatki lub czasy klatek, czas rysowania i pamięć szczytową oraz po powrotach. Użyj dostępnych instrumentów Xcode (Animation Hitches, Time Profiler, Allocations) lub kontrolowanych znaczników czasu. Podaj liczbę prób, jednostki, źródło śladu i różnice. Próbkowanie CPU samo nie mierzy czasu prezentacji. Sprawdź, czy SkillLayout.shared nie jest przebudowywany na każdym ruchu i czy CADisplayLink ustaje po animacji.
