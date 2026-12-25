# Dane offline · granice i zgodność

```mermaid
flowchart TD
 S[Teksty i źródła] --> A[Pakiet Academy]
 A --> C[Katalog i lekcje]
 C --> J[Journal oraz DayBook]
 B[base.json] --> P[Player i ProgressData]
 P <--> K[Współdzielony Keychain w iOS]
 K <--> W[Widget]
 C --> G[SkillGraph]
 B --> G
 G --> M[Projekcja Atlasu]
 J --> M
 P --> M
 U[Kamera i filtry] --> M
 H[health.json] --> Q[Pytania na wizytę]
```

|Właściciel|Odczyt i zapis dzisiaj|Granica dla 3.x|
|---|---|---|
|[Academy](../../iOS/App/Learning.swift#L178)|UserDefaults ascend.learning.v1, JSON całego Journal. Kursy, odpowiedzi, historia, zainteresowania i opcjonalny DayBook.|Nie nadpisywać nieczytelnych danych. Nie kopiować notatek do rozszerzenia.|
|[Plan](../../iOS/Shared/Plan.swift#L133)|iOS używa Keychain, rewizji, do czterech podejść przy zapisie i dostępności po pierwszym odblokowaniu na tym urządzeniu.|Sprawdzić konflikt aplikacja–widget i niedostępność przed pierwszym odblokowaniem. Brak odczytu nie oznacza pustego planu.|
|[Planer](../../iOS/App/Planner.swift#L262)|practice- i ID kursu identyfikują jedno ćwiczenie. Własne zadanie może mieć skillID.|Przełożenie aktualizuje istniejący wpis. Nie liczyć ćwiczenia ponownie jako własnego zadania.|
|[Atlas](../../iOS/docs/ATLAS_ARCHITECTURE.md)|ascend.atlas.v2, odzyskanie wyboru i filtrów z v1, osobno przeliczany postęp.|Nie uzależniać ukończeń od kamery, nie zapisywać każdej klatki gestu.|
|[Artykuły](../../iOS/App/Ascend.swift#L216) i [zdrowie](../../iOS/App/Health.swift#L23)|bookmarks i healthQuestions osobno od Journal.saved.|Wspólna biblioteka jako widok z typem i ID. Zachować dotychczasowe klucze i odseparować prywatne pytania.|

**P1 do sprawdzenia.** [Academy](../../iOS/App/Learning.swift#L180) blokuje zapis po błędzie odczytu, lecz update dalej zmienia stan w pamięci. Przed potwierdzeniem wykonania zasygnalizować tryb tylko do odczytu. Błąd kodowania również wymaga widocznego stanu i próby ponowienia. P2. [Pole odpowiedzi](../../iOS/App/Lesson.swift#L274) wywołuje update z każdą zmianą tekstu, więc koszt pełnego kodowania rośnie wraz z dziennikiem. Najpierw zmierzyć. Dopiero potem rozważyć bufor edytora z zapisem po pauzie, wyjściu i przejściu w tło.

## Kontrakt migracji przed przyszłą edycją

[Generator](../../learning/build.py#L34) numeruje rozdziały według kolejności, wyznacza ID bloku z treści i wersję z wejścia oraz quizu. Zmiana tekstu może przerwać powiązanie pozycji. [Record.migrate](../../iOS/App/Learning.swift#L68) archiwizuje próby według wersji, nie przenosi znaczenia rozdziałów. Zachować wszystkie dotychczasowe ID. Dla nowych fragmentów i pytań zaplanować jawne stałe identyfikatory oraz tabelę odpowiedników zakotwiczoną w parze wersji.

1. W osobnej kopii porównać indeks, kursy, links, pytania z poprawnymi odpowiedziami, źródła, ID grafu i odwołania w planie. Przy zmianie sensu pod niezmienionym ID przerwać integrację.
2. Przygotować syntetyczne zapisy pusty, w połowie, przeczytany, ukończony z próbami i praktyką, starszy bez skillID oraz uszkodzony. Zachować wejście bez zmian.
3. Wykonać A → B → ponowne B → A. Sprawdzić daty, notatki, widziane fragmenty, zakładki, wyniki danej wersji, miejsce powrotu i pojedynczą praktykę. Brak mapowania bloku wymaga powrotu do potwierdzonego rozdziału. Przy braku odpowiednika pokazać wybór, zachować starą pozycję.
4. Przy błędzie przerwać zapis, zachować stary magazyn i umożliwić ponowne otwarcie starszego pakietu. Niezależnie sprawdzić offline oraz duplikaty po szybkim dwukrotnym działaniu. To projekt procedury. Rzeczywista para nowych wersji nie powstała.

Przed wieloma profilami, historią medyczną lub synchronizacją wymagana osobna decyzja o magazynie transakcyjnym i granicach eksportu. Obecnie wystarczy zachować lokalnych właścicieli i testować ich kontrakty. Żaden nowy schemat ani backend nie jest częścią etapu 3.0.
