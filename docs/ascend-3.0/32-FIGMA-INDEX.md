# ASCEND — Product Design 3.0

[Prywatny plik i spis sekcji](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-730) · [Uruchom prototyp](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-44&scaling=contain) · [Ekran startowy w edytorze](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-44)

Jeden szkic w planie Starter. Przed wstawieniem zawartości ustawiono dostęp wyłącznie dla zaproszonych. Na liście był tylko właściciel. Ekrany wykorzystują dane demonstracyjne i autorskie elementy Figmy. Ryciny 2A, kod aplikacji i zrzuty symulatora pozostają lokalne.

## Osiem dróg

|Scenariusz|Prezentacja|Edycja|
|---|---|---|
|1. Pierwszy start|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-55&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-55)|
|2. Plan dnia|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-312&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-312)|
|3. Nauka|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-680&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-680)|
|4. Mapa|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1055&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1055)|
|5. Wygląd|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1474&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1474)|
|6. Zdrowie|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1749&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1749)|
|7. Kalendarz|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1985&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-1985)|
|8. Widżet|[Uruchom](https://www.figma.com/proto/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2275&scaling=contain)|[Otwórz ekran](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2275)|

## Wynik kontroli

- 147 ramek 440 × 956 pt. Indeks, 49 kroków, 49 pauz, 15 porównań, 11 stanów dnia, 14 widoków mapy, 6 czytnika i 2 profilu. Osobno 9 układów widżetów.
- Weryfikacja w zapisanym pliku przez Figma MCP. Osiem wejść i po pięć kontroli na krok dało 253 poprawne cele. Sprawdzono poprzedni i następny krok, zamknięcie, wznowienie oraz wyjście do indeksu. Aktywna karta nie otwiera ponownie samej siebie. Ostatni odczyt zwrócił 915 akcji z celem, łącznie z instancjami i nawigacją pomocniczą. Test 253 celów obejmuje główne ścieżki.
- 40 zestawów, 137 wariantów, 18 zmiennych kolorów, 14 stylów tekstu. Na tymczasowej instancji przycisku zmieniono podpis, ustawiono Pressed i odczytano powiązanie ze zmienną pressed oraz wartość #DD8734. Po teście usunięto instancję. Oba warianty wyboru mają interakcję. Kontrola pionowa tekstu w ramkach o stałym układzie nie wykazała przekroczeń dolnej krawędzi.
- Ograniczenia. To prototyp ścieżek z ustalonym wynikiem. Wybory nie przeliczają planu. Wyszukiwanie i zapis są symulowane. Dodatkowe widoki Atlasu pokazują stany, gesty można sprawdzić w [lokalnej mapie](atlas.html). Przejścia są natychmiastowe. Live Activity i powiadomienia to koncepcje. Część zestawów prezentuje treść i stany w uproszczonej formie. Style są dostępne w pliku, część tekstów ma indywidualne ustawienia. W Brave przeszedłem przyciskami wszystkie 8 głównych ścieżek od indeksu do indeksu (49 kroków). W planie dnia sprawdziłem również zadanie, pauzę, wznowienie na tym samym kroku i dwukrotny powrót. Pozostaje odbiór właściciela oraz test pobocznych interakcji.
- [Porównanie lokalne](directions.png) zawiera ryciny i różni się od wersji Figma. Plik figma-draft.js to pierwotny szkic generatora. Nie uruchamiać go w istniejącym dokumencie.

## Eksporty z Figmy

[Start](figma-start.png) · [Dzisiaj](figma-shot.png) · [Odkrywaj](figma-discover.png) · [Mapa](figma-map.png) · [Atlas](figma-atlas.png) · [Czytnik](figma-reader.png) · [Profil](figma-profile.png)

## Sekcje

- [00 — Cover & Index](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-119)
- [01 — Product Vision](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-157)
- [02 — Current App Audit](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-167)
- [03 — Competitive Research](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-177)
- [04 — Moodboard](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-187)
- [05 — Information Architecture](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-213)
- [06 — User Journeys](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-225)
- [07 — Design Principles](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-237)
- [08 — Design Tokens](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-249)
- [09 — Typography](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-273)
- [10 — Colors & Materials](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-283)
- [11 — Icons & Illustrations](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-307)
- [12 — Components](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-343)
- [13 — Component States](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-355)
- [14 — Navigation](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-367)
- [15 — Onboarding](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-379)
- [16 — Today](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-391)
- [17 — Discover](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-403)
- [18 — Academy](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-415)
- [19 — Reader](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-427)
- [20 — Atlas](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-439)
- [21 — Health](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-451)
- [22 — Profile](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-463)
- [23 — Planner](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-475)
- [24 — Progress & Analytics](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-488)
- [25 — Personalization](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-503)
- [26 — Product Database](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-515)
- [27 — Widgets](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-527)
- [28 — Live Activities](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-539)
- [29 — Notifications](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-552)
- [30 — Empty & Error States](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-563)
- [31 — Accessibility](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-574)
- [32 — Motion](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-584)
- [33 — Interactive Prototypes](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-620)
- [34 — Future Features](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-632)
- [35 — Developer Handoff](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-642)
- [36 — Changelog](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-652)
- [37 — Roadmap](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=4-662)

## Porównania i dni

- [A / Dzisiaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2537)
- [B / Dzisiaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2589)
- [C / Dzisiaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2615)
- [A / Odkrywaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2667)
- [B / Odkrywaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2719)
- [C / Odkrywaj](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2745)
- [A / Atlas](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2797)
- [B / Atlas](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2830)
- [C / Atlas](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2863)
- [A / Słuchanie w praktyce](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2896)
- [B / Słuchanie w praktyce](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2948)
- [C / Słuchanie w praktyce](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-2974)
- [A / Profil](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3026)
- [B / Profil](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3078)
- [C / Profil](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3104)
- [Dzień 1](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3156)
- [Dzień 2](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3208)
- [Dzień 3](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3260)
- [Dzień 4](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3312)
- [Dzień 5](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3364)
- [Dzień 6](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3416)
- [Dzień 7](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3468)
- [Dzień 8](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3520)
- [Dzień 9](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3572)
- [Dzień 10](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3624)
- [Dzień 11](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3676)

## Dodatkowe stany

- [Świat](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-250)
- [Dziedzina](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-284)
- [Gałąź](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-306)
- [Kompetencja](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-328)
- [Węzeł](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-350)
- [Rozpoczęty](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-372)
- [Ukończony](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-394)
- [Zablokowany](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-416)
- [Polecana ścieżka](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-438)
- [Filtr](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-460)
- [Wyszukiwanie](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-482)
- [Powiązania](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-504)
- [Powrót](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-526)
- [Zmiana kategorii](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-548)
- [Spis](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-570)
- [Skupienie](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-590)
- [Zaznaczenie](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-608)
- [Notatka](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-628)
- [Wnioski](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-646)
- [Źródła](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-666)
- [Historia](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-684)
- [Preferencje](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=5-704)

## Komponenty

- [Button/Primary](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-43)
- [Choice / Select](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-52)
- [Navigation/Bar](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3740)
- [Navigation/Tabs](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3753)
- [Header/Page](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3762)
- [Header/Section](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3778)
- [Input/Search](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3795)
- [Input/Category](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3808)
- [Input/Segment](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3825)
- [Button/Secondary](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3835)
- [Button/Icon](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3852)
- [Card/Course](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3869)
- [Card/Article](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3882)
- [Card/Mission](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3903)
- [Row/Routine](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3920)
- [Row/Habit](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3933)
- [Progress/Bar](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3952)
- [Progress/Ring](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3965)
- [Calendar/Week](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3978)
- [Calendar/Date](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-3991)
- [Data/Stat](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4004)
- [Notice/Banner](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4017)
- [Sheet/Bottom](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4029)
- [Sheet/Full](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4042)
- [Navigation/Toolbar](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4055)
- [Quiz/Option](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4072)
- [Quiz/Feedback](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4092)
- [Reader/Knowledge](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4104)
- [Reader/Exercise](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4121)
- [Health/Evidence](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4137)
- [Card/Product](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4157)
- [Card/Health](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4177)
- [Atlas/Node](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4198)
- [Atlas/Connection](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4211)
- [Atlas/Detail](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4231)
- [State/Empty](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4240)
- [State/Loading](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4249)
- [State/Error](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4262)
- [State/Offline](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4271)
- [State/Completion](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4284)

## Widżety

- [Mały • zadanie](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4285)
- [Mały • lekcja](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4289)
- [Mały • plan](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4293)
- [Średni • plan](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4297)
- [Średni • kurs](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4301)
- [Duży • dzień](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4305)
- [Blokada • akcja](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4309)
- [Blokada • postęp](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4312)
- [Blokada • skrót](https://www.figma.com/design/BGSRr6hU3o411n0bq4TYoz/ASCEND?node-id=3-4315)
