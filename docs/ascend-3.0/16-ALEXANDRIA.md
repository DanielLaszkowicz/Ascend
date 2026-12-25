# Alexandria · obieg redakcyjny

Stan obecny obejmuje [tekst sales3](../../learning/sales3.txt), [rejestr adresów](../../learning/review.json), [generator](../../learning/build.py#L31) i [wynik kursu](../../iOS/App/Academy/sales3.json). Redakcyjne dossier i rejestr twierdzeń poniżej są projektem. Nie uruchamiano generatora ani nie potwierdzano merytorycznie publikacji.

## Model do zastosowania w lokalnej redakcji

|Rekord|Wymagane pola i reguły|
|---|---|
|Dossier|ID, pytanie, odbiorca, granice decyzji, autor, wykaz braków i data następnej oceny|
|Źródło|ID, rodzaj, autor, wydawca, rok, wydanie, URL lub ISBN, strona albo sekcja, dostęp, konflikt interesów, termin kontroli|
|Twierdzenie|ID, własne sformułowanie, kontekst i populacja, lista źródeł za i przeciw z dokładnym miejscem, ograniczenia i status|
|Recenzja|ID wersji, kompetencje recenzenta, zakres, data, decyzja i uzasadnienie, termin ważności. Zmiana objętego twierdzenia ponownie otwiera ocenę.|
|Lekcja|Stałe ID kursu, rozdziałów, fragmentów i pytań, użyte twierdzenia, sytuacja, wybór, konsekwencja, granice zastosowania, zadanie i miara|
|Wydanie|Wersja, wykaz różnic, mapa ID, testy, zakres akceptacji, poprzedni pakiet do przywrócenia|

Hierarchia oceny dotyczy twierdzenia. Badanie opisujemy według metody i próby, syntezę według jakości i zgodności wyników, książkę według wydania i podstaw, model branżowy według kontekstu. Producent może dokumentować własną specyfikację. Forum, Reddit i opinie służą do wykrywania pytań lub opisania jednostkowego doświadczenia. Bez kopiowania całych wypowiedzi i danych autorów. Przy sprzeczności zestawić populację, miarę, metodę i datę. Gdy nie da się rozstrzygnąć, pokazać ograniczenie lub wstrzymać publikację. Sam działający URL nie potwierdza tezy.

```mermaid
flowchart LR
 A[Dossier] --> B[Rejestr źródeł] --> C[Twierdzenia i kontrdowody]
 C --> D{Ocena redakcji}
 D -->|Braki| A
 D -->|Ryzyko| E{Ekspert}
 E -->|Korekta| C
 E -->|Zgoda dla wersji| F[Szkic i zadanie]
 D -->|Niskie ryzyko i podstawa| F
 F --> G[Recenzja lekcji i sprawdzenie zakresu zgody]
 G --> H[Porównanie ID i migracja w kopii]
 H --> I{Odbiór}
 I -->|Błąd| F
 I -->|Akceptacja| J[Pakiet offline i termin przeglądu]
```

## Dossier pilotażowe · sales3 „Słuchanie w praktyce”

Pytanie redakcyjne dotyczy rozróżnienia obserwacji od wniosku podczas badania potrzeb. Obecny plik wiąże źródło 8b5649ebe550, Program on Negotiation, z sales3-2 i sales3-4. Data 2026-12-24 pochodzi z pliku. Brak wskazania konkretnego akapitu źródła i rozstrzygnięcia zgodności.

|Twierdzenie do sprawdzenia|Podstawa i status|Decyzja|
|---|---|---|
|Parafraza może pomóc rozmówcy skorygować interpretację.|Kandydat 8b5649ebe550, rozdziały 2 i 4. Praktyka branżowa, wymaga odczytu oryginału.|Sprawdzić zakres w źródle i dopisać miejsce.|
|Z późnego zauważenia wiadomości nie wynika chwila jej pobrania.|Wnioskowanie w autorskim przykładzie, quiz 1. Brak potrzeby powoływania się na skuteczność techniki.|Pokazać, czego jeszcze nie wiadomo.|
|Parafraza zwiększa sprzedaż.|Brak dowodu w tej mapie. Hipoteza do odrzucenia na tym etapie.|Nie dopisywać do kursu.|

Próba transferu do innej sytuacji. Rozmówca mówi „Fakturę znalazłem dopiero po terminie”. Wybór „Czyli przyszła za późno?” przypisuje przyczynę i może skierować rozmowę do niewłaściwego działu. „Kiedy po raz pierwszy zobaczył pan dokument?” ustala fakt. Po korekcie „Widziałem wcześniej, ale nie rozpoznałem nadawcy” zapytać o oznaczenie wiadomości. W praktyce porównać pierwsze i drugie pytanie. Nie przedłużać rozmowy po odmowie. To szkic redakcyjny bez przeglądu eksperckiego.

**P2.** [Generator](../../learning/build.py#L51) określa rodzaj źródła według domeny i przypisuje zakres pozycyjnie. Przestawienie bibliografii może zmienić przypisanie. 17 z 30 kursów ma jedno źródło, 11 dwa, 2 trzy. Liczba nie mierzy jakości. Najpierw recenzja twierdzeń i przypisań dla sales3, następnie Kariera, Wygląd, Styl, Relacje, Forma i Zdrowie. Nie wydłużać lekcji dla progu słów. [Warunki migracji](26-DATA-ARCHITECTURE.md) obowiązują przed każdą przyszłą integracją.
