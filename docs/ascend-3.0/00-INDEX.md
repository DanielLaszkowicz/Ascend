# Ascend 3.0 • fundament projektowy

[Otwórz lokalną pracownię](index.html) · [8 ścieżek](studio.html) · [Mapa produktu](index.html#map) · [Atlas](atlas.html) · [Biblioteka](library.html) · [Backlog](index.html#backlog)

**Rekomendacja.** Zachować pięć zakładek i istniejące ilustracje. Zmienić podpis środkowej karty na Atlas po potwierdzeniu przez właściciela. W 3.1 najpierw zabezpieczyć odczyt, potwierdzanie zapisu i trasy. Dzisiaj oraz widżet powinny mówić wprost, jakich czynności dotyczy licznik. Największą szansą produktu jest powrót z lekcji do rzeczywistej próby i oceny jej rezultatu. Nie wykazano jeszcze wpływu na nawyki.

**Stan.** 4 skrypty kontrolne zaliczone. XCTest 9 z 10, testFreshSimulator wykazał blokadę przejścia do misji z drzewa. Ta sama misja otwiera się przez link. Szczegóły w [nawigacji](10-NAVIGATION.md). Lokalny checkout v2.2.1, projekty 3.0 na danych demonstracyjnych. [Próby natywne](02-RUNTIME.md) oraz [spis kadrów](02-EVIDENCE.md) są oddzielone od [przeglądu kodu](02-CURRENT-STATE-AUDIT.md). [Prototyp Figma](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-44&scaling=contain) i [spis projektów oraz testów](32-FIGMA-INDEX.md). [Kontrole](31-VERIFICATION.md) i [dziennik](WORKLOG.md). Bez zmian w kodzie produkcyjnym.

![A Editorial Intelligence, B Premium Native, C Ascend Identity](preview.png)

## Od decyzji do wdrożenia

- [Wizja i miernik pilotażu](01-PRODUCT-VISION.md) · [badanie porównawcze](03-COMPETITIVE-RESEARCH.md) · [inspiracje](03-moodboard.svg) · [rejestr decyzji](30-DECISIONS.md)
- [Architektura](04-INFORMATION-ARCHITECTURE.md) · [ścieżki](05-USER-JOURNEYS.md) · [nawigacja](10-NAVIGATION.md) · [zależności danych](26-DATA-ARCHITECTURE.md)
- [Ocena kierunków](06-DESIGN-PRINCIPLES.md) · [15 ekranów](directions.png) · [SVG](svg) · [system](07-DESIGN-SYSTEM.md) · [tokeny](design-tokens.json) · [komponenty i SwiftUI](08-COMPONENT-LIBRARY.md) · [ruch](09-MOTION-SYSTEM.md)
- [Dzisiaj](11-TODAY.md) · [11 stanów](days.png) · [Odkrywaj](12-DISCOVER.md) · [Academy](13-ACADEMY.md) · [wynik kursu](outcome.html) · [czytnik](14-READER.md) · [Atlas](15-ATLAS.md)
- [Alexandria](16-ALEXANDRIA.md) · [drzewo wiedzy](27-KNOWLEDGE-TREE.md) · [kursy](13-kursy.csv) · [węzły](27-atlas.csv) · [zdrowie](17-HEALTH.md)
- [Profil](18-PROFILE.md) · [personalizacja](19-PERSONALIZATION.md) · [produkty](20-PRODUCT-DATABASE.md) · [widżety](21-WIDGETS.md) · [makiety widżetów](widgets.png) · [ekosystem](22-APPLE-ECOSYSTEM.md)
- [Audyt techniczny](23-TECHNICAL-AUDIT.md) · [indeks SwiftUI](02-SWIFTUI.md) · [wydajność](24-PERFORMANCE.md) · [dostępność](25-ACCESSIBILITY.md)
- [Roadmapa](28-ROADMAP.md) · [pierwsze 20 i dalsze zadania](29-BACKLOG.md) · [CSV](backlog.csv) · [prompt 3.1](33-NEXT-STEPS.md)

Otwieraj HTML z tego katalogu w Chrome z zachowaniem struktury repo. Plansze A/B/C, dni i widżety są materiałami porównawczymi. W pracowni wybór kierunku nie zmienia danych scenariusza. Po zmianie dokumentów zaktualizuj dane indeksu poleceniem python3 build-index.py.
