# Kontrakt biblioteki 3.0

Proponowane nazwy zestawów w Figmie, bez deklaracji opublikowania. „Baza” wskazuje istniejący punkt zaczepienia w kodzie. Znak + oznacza nowy wariant lub wydzielenie z bieżącego ekranu. Wspólne [tokeny](07-DESIGN-SYSTEM.md) i [ruch](09-MOTION-SYSTEM.md).

Każdy komponent ma Default. P oznacza Pressed, S Selected, D Disabled, L Loading, C Completed, K Locked, E Error, X parę Expanded / Collapsed. Stany dotyczą komponentu lub wskazanej części. Nie mnożymy ich przez siebie. Przytrzymanie zmienia tylko warstwę akcji. Ładowanie blokuje ponowne wysłanie, błąd zachowuje treść. Zablokowany krok nadal otwiera wymagania. Warianty X dzielą ten sam identyfikator i zwracają fokus na nagłówek.

|Zestaw|Stany|Semantyka i własność|Baza → odwzorowanie SwiftUI|
|---|---|---|---|
|Navigation/Bar|P D|Nazwa miejsca i powrót do rodzica|Root → NavigationStack i toolbar|
|Navigation/Tabs|P S|Stałe obszary, osobna historia|Root → TabView z trwałymi tagami|
|Header/Page|P|Jeden tytuł, akcje obok|PageHeader → HStack z nagłówkiem|
|Header/Section|X P|Rozwiń grupę, odczytaj liczność|+ DisclosureGroup|
|Input/Search|P L E|Szukana fraza i wyczyszczenie|SearchLine → TextField|
|Input/Category|S P|Jeden filtr obszaru, dostępne „Wszystkie”|CategoryBar → ScrollView i Button|
|Input/Segment|S P D|Zmiana reprezentacji tych samych danych|+ Picker segmented|
|Button/Primary|P D L|Jedna decyzja, ciemny napis|+ ButtonStyle z accent|
|Button/Secondary|P D|Alternatywa lub odłożenie|+ Button na interactive|
|Button/Icon|P S D|Zakładka z nazwą aktualnej czynności|SaveLesson → Button z Label|
|Card/Course|P C K|Otwórz kurs lub kontynuuj, zakładka osobno|CourseTile → NavigationLink obok Button|
|Card/Article|P S|Otwórz konkretny tekst, zapisz|ReadingRow i SaveCard|
|Card/Mission|P C K E|Najbliższy krok i przyczyna blokady|DailyFocusCard → osobne przyciski|
|Row/Routine|P C D|Zmień jedno wystąpienie lub otwórz serię|PlannerRow → Button i menu|
|Row/Habit|P C|Zapisz próbę dnia, pokaż tydzień|+ Toggle i ActivityStrip|
|Progress/Bar|C L|Ułamek rozdziałów z mianownikiem|+ ProgressView z wartością tekstową|
|Progress/Ring|C|Postęp jednego celu, brak danych to opis|Dashboard → Gauge|
|Calendar/Week|P S|Dzień lokalny, dziś i wybór odrębne|WeekStrip → przyciski z pełną datą|
|Calendar/Date|S D|Termin planu, anulowanie nie zapisuje|+ DatePicker|
|Data/Stat|L E|Liczba z jednostką i okresem|+ Text.monospacedDigit i accessibilityValue|
|Notice/Banner|E P|Ostrzeżenie o zapisie, otwórz pomoc|Root → safeAreaInset|
|Sheet/Bottom|X|Kontekst nad treścią, powrót bez utraty pozycji|+ sheet z presentationDetents|
|Sheet/Full|D E|Długi formularz z anulowaniem i zapisem|+ fullScreenCover z NavigationStack|
|Navigation/Toolbar|P D S|Akcje bieżącego ekranu|+ ToolbarItem|
|Quiz/Option|P S D|Odpowiedź przed zatwierdzeniem|+ CourseReader → Button z isSelected|
|Quiz/Feedback|C E X|Konsekwencja wyboru i uzasadnienie|+ CourseReader → Label i Text|
|Reader/Knowledge|X|Teza, przykład i źródło|+ EditorialBlock → VStack|
|Reader/Exercise|P C E|Decyzja o dodaniu praktyki do dnia|PracticePanel → Button|
|Health/Evidence|P X|Jakość źródła i data przeglądu|+ DisclosureGroup|
|Card/Product|P S X|Dla kogo, ograniczenia i cena ze źródłem|+ NavigationLink i osobny zapis|
|Card/Health|P X K|Informacja, status recenzji, granice zastosowania|+ HealthHub i HealthDetail|
|Atlas/Node|P S K C|Kompetencja, wymagania i postęp|SkillMap.swift → renderer i równoważny wybór z listy|
|Atlas/Connection|S K|Linia hierarchii, relacji lub wymagania z opisem przy celu|SkillMap.swift → Core Graphics|
|Atlas/Detail|X K C|Wybrany węzeł i możliwa praktyka|SkillDetail → sekcje i akcje|
|State/Empty|P|„Brak zapisanych kursów”, przejdź do katalogu|+ ContentUnavailableView|
|State/Loading|L|Odczyt lokalny, znany zakres jeśli dostępny|+ ProgressView z opisem|
|State/Error|E P|„Nie zapisano”, spróbuj ponownie|+ Label i Button|
|State/Offline|P|Tylko dla zewnętrznego źródła, pokaż lokalny materiał|+ Link oraz Text|
|State/Completion|C P|Potwierdzenie i kolejny krok lub koniec|+ Label i Button|

## Składanie i odbiór

W Figmie zdefiniuj pola tekstowe title, detail, action, właściwości logiczne showsArt i showsBookmark, podmianę instancji icon. Auto Layout pionowy, szerokość Fill, wysokość Hug, akcja minimum 44 pt. Zakładkę umieść jako sąsiada głównej akcji. Nie dodawaj pływającego przycisku nad przewijaną listą. W Dzisiaj użyj jednej akcji w dolnym pasku bez zasłaniania ostatniego wiersza.

W instancji Card/Course ustaw długi polski tytuł, wyłącz art i włącz bookmark. Przejdź do kursu i wróć bez przesunięcia listy. Zapis zakładki nie otwiera kursu. Dla Quiz/Option sprawdź różnicę między błędem technicznym a niepoprawną odpowiedzią. Przy zerowym mianowniku Progress/Bar ma stan Empty, nigdy „0% opanowania”. Dla każdej akcji powtórz próbę VoiceOver, bez koloru i przy AX5.

## Lokalny przegląd

[Przełączaj zestawy i ich warianty](library.html). [Przykładowa karta](library.png) oraz [dane](kit.js). 135 kombinacji z 39 zestawów, w tym warianty podstawowe. To przegląd stanów i semantyki, część próbek ma wspólny uproszczony układ. Przyciski wyboru stanu pokazują rezultat wizualny. Zachowanie produkcyjnych kontrolek i propagacja zmiennych w Figmie wymagają odrębnego sprawdzenia.
