# Ruch • specyfikacja iOS 17

Wartości w ms są propozycją poza czasami odczytanymi z [PressStyle](../../iOS/App/Courses.swift#L29), [DS.motion](../../iOS/App/Design.swift) i [kamery](../../iOS/App/SkillMap.swift#L190). „System” oznacza czas, krzywą, przerwanie i redukcję sterowane przez iOS. RM to Reduce Motion. „Skok” oznacza natychmiastową zmianę bez animacji, z zachowaniem gestu bezpośredniego. N, Ś i W oznaczają prognozowany niski, średni i wysoki koszt do profilowania. Nie są wynikami pomiaru.

|Cel i wyzwalacz|Od → do|Czas i krzywa|Przerwanie|RM|Implementacja i koszt|
|---|---|---|---|---|---|
|Orientacja po wyborze karty|A → zachowana historia B|0, bez interpolacji|Ostatni wybór|Skok|TabView Ś, odtworzenie treści|
|Kontekst po dotknięciu kursu|Karta → program|System|System|System|NavigationLink Ś, okładka|
|Wznowienie po wyborze rozdziału|Program → kotwica|System|Anuluj przewijanie przy dotyku|System, pozycja bez lotu|NavigationStack Ś, skład tekstu|
|Powrót gestem czytnika|Blok → program|System|Anulowany gest pozostawia blok|System|NavigationStack Ś|
|Ujawnienie po stuknięciu nagłówka|Zwinięta → pełna treść|200 easeInOut|Odwróć na bieżącej wysokości|Skok|DisclosureGroup Ś, layout|
|Potwierdzenie zapisu zadania|Brak → wiersz|180 easeOut, opacity|Edycja przejmuje fokus|Skok|ForEach N|
|Potwierdzenie wykonania|Koło → znacznik|160 easeOut|Cofnij do wartości zapisanej|Skok|Image N|
|Zapis zakładki|Kontur → pełny symbol|160 easeOut|Nowy wybór zastępuje|Skok|SaveLesson N|
|Domknięcie po ostatnim warunku|Wynik → podsumowanie|280 easeOut, opacity|Wyjście kończy efekt|Skok|VStack Ś|
|Aktualizacja po ukończeniu kursu|Stary → nowy licznik kompetencji|200 easeInOut|Użyj ostatniej wartości|Skok|ProgressView N|
|Zakotwiczenie gestu pinch|Bieżąca → wskazana skala|Czas gestu 1 do 1, korekta 160 smoothAtlas|Kolejny dotyk zatrzymuje korektę|Gest i skok korekty|SkillMap W, przerysowanie|
|Ustawienie po wyborze węzła|Kadr → dopasowany węzeł|360 smoothAtlas|Przechwyć bieżącą kamerę|Skok|CADisplayLink W|
|Czytelność przy przejściu progu|Dziedzina → gałąź → etykiety|Zależnie od skali, bez osobnego zegara|Odwróć zgodnie ze skalą|Bez przenikania|Renderer W, etykiety|
|Wymaganie spełnione po zapisie|Kłódka → dostępny krok|180 easeOut|Bez powtórki po powrocie|Skok|Symbol i tekst N|
|Podgląd po otwarciu szczegółów|Węzeł → panel|System|System|System|sheet Ś|
|Zmiana dnia po wyborze|Data → wybrana data i lista|160 easeOut, opacity|Odrzuć nieaktualny wynik|Skok|WeekStrip Ś, filtr|
|Błąd po zapisie|Brak → widoczny komunikat|180 easeOut|Pozostaw do rozwiązania|Skok|safeAreaInset Ś|
|Reakcja na dotyk|Skala 1 → 0,986 → 1|160 easeOut|Wyjście palca przywraca stan|Tylko zmiana barwy|ButtonStyle N|
|Haptyka po zatwierdzeniu|Cisza → pojedynczy sygnał|System|Nie kolejkuj|Według ustawień, niezależnie od ruchu|sensoryFeedback N|

## Próba

[SensoryFeedback](https://developer.apple.com/documentation/swiftui/sensoryfeedback) stosuj po zmianie wartości. Selection przy zakładce, success przy domknięciu, bez dwóch zdarzeń za ten sam wynik. Zmiana tekstu i symbolu działa bez haptyki. Powiadomienia lokalne poza aplikacją animuje system. Nie uzależniaj zapisu od końca animacji.

W Figmie użyj przejść między wariantami dla nacisku i zakładki, Dissolve dla potwierdzenia, osobnych kadrów dla skali. Dla RM Instant. Figma nie weryfikuje zachowania równoczesnych palców, przerwania systemowego gestu, haptyki ani wydajności. Na symulatorze powtórz z RM włączonym i wyłączonym. Przerwij lot na początku, w połowie i przy celu. Porównaj ID, filtr, środek, skalę i liczbę zapisów po powrocie. W Instruments sprawdź koszt ponownego składu i rysowania w tej samej sekwencji. Próba dotykowa na urządzeniu pozostaje poza zgodą.
