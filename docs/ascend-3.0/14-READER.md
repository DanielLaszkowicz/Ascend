# Czytnik · specyfikacja iPhone 16 Pro Max

[ReadingPage](../../iOS/App/Lesson.swift#L55) ładuje lekcję przy otwarciu, ukrywa zakładki, mierzy akapity i zapamiętuje pozycję po 280 ms przerwy, wyjściu lub dezaktywacji. Koniec lektury prowadzi dziś przez podsumowanie, praktykę, quiz i zakończenie. Wznowienie może skierować wprost do praktyki. Pole „Twoja odpowiedź” należy do ćwiczenia. Prywatne adnotacje do konkretnych fragmentów wymagają oddzielnej funkcji.

## Makieta treści i zachowanie

|Strefa 440 × 956 pt w pionie|Wersja krótka|Sesja 15–30 min|
|---|---|---|
|Pod górną safe area|Wstecz, tytuł, zapisz|Wstecz, spis z bieżącym rozdziałem, menu tekstu i skupienia|
|Początek|Jedno pytanie i czas|Cel, oddzielny czas lektury i ćwiczenia, możliwość powrotu do pozycji|
|Kolumna tekstu 392 pt|Teza, przykład, jeden wniosek|Nagłówek 26, tekst 19 i interlinia dodatkowa 6, odstępy 22 pt zgodnie z bieżącą bazą. Wszystko skaluje się z Dynamic Type.|
|Ilustracja|2A tylko jeśli wyjaśnia treść|Plate dopasowany w całości. Diagram z podpisem i listą kroków jako alternatywą. Zasoby dekoracyjne pomijane przez VoiceOver.|
|Praktyka|Jedna decyzja i wyjaśnienie|Rozwiązanie, konsekwencja, sprawdzenie na innym przykładzie, opcjonalne zadanie|
|Nad dolną safe area|Zapisz lub przejdź do kursu|Jedna czynność zależna od etapu. Po otwarciu klawiatury ustępuje miejscu edytorowi.|
|Koniec|Źródło i data|Wnioski, źródła przypisane do rozdziału, historia prób, przejście do planu|

**Do zaprojektowania.** Skupienie włącza się jawnie, chowa przyciski pomocnicze, pozostawia powrót i kontrolkę „Pokaż narzędzia”. Bez automatycznego skakania paska przy przewijaniu. W spisie widoczne „Czytasz”, „Odwiedzony”, „Przed Tobą” i przycisk powrotu do pozycji sprzed skoku. Nie wymuszać timera.

Zaznaczenie → „Wyróżnij” lub „Dodaj notatkę”. Alternatywa dostępna z akcji VoiceOver na akapicie. Zapamiętać ID kursu, wersję, ID bloku, zakres znaków i krótki kontekst. Po edycji tekstu potwierdzić zgodność fragmentu. Przy niejednoznaczności pokazać notatkę w „Bez przypisania” i pozwolić wskazać nowe miejsce. Żadnej automatycznej publikacji.

## Ryzyka i odbiór

- P2. [Ładowanie](../../iOS/App/Lesson.swift#L68) kończy się komunikatem bez ścieżki naprawy w treści. Zachować powrót do katalogu i historię. Przy braku lokalnego zasobu podać nazwę kursu oraz możliwość otwarcia innego. Samo odświeżanie sieci nie przywróci pliku w pakiecie.
- P2, ryzyko do pomiaru. [Pomiary akapitów](../../iOS/App/Lesson.swift#L142) w pełnym VStack warunkują odtworzenie przewinięcia. Zmierzyć długi kurs i zmianę skali tekstu przed rozważeniem leniwego układu. Utrata kotwicy dyskwalifikuje optymalizację.
- Próba odbiorowa na syntetycznej sesji. Zatrzymać się w połowie przykładu, zmienić rozmiar, przejść do tła, wrócić i otworzyć spis. Wymagany ten sam akapit po wznowieniu, odczyt nagłówków w kolejności, pełne przyciski 44 pt, brak przykrycia ostatniego źródła oraz zachowana odpowiedź po powrocie z planu. Osobno wykonać próbę przez 30 minut i z Reduce Motion. To kryteria, nie wyniki.
