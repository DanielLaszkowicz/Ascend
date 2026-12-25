# Decyzje techniczne na podstawie checkoutu

Stan 9c18f5f. Projekt w iOS, źródła redakcyjne w learning, dokumentacja w iOS/docs. [Indeks implementacji](02-SWIFTUI.md) ułatwia przejście od ekranu do definicji, [własność danych](26-DATA-ARCHITECTURE.md) określa granice magazynów. Git v2.2.1, produkt Debug 1.0 (1). P3 przed wysyłką uzgodnić numerację obu targetów, aby raport błędu wskazywał właściwą wersję.

|Priorytet i dowód|Skutek lub ryzyko|Decyzja i próba|
|---|---|---|
|P1 [Learning.swift 178–208](../../iOS/App/Learning.swift#L178) oraz [ostrzeżenie w Root](../../iOS/App/Ascend.swift#L71)|Po błędzie odczytu jest ostrzeżenie, a blokada zapisu nie wyklucza edycji w pamięci. Kodowanie może zakończyć się cicho.|Wprowadzić jawne wyniki operacji i zakaz potwierdzenia nieudanej zmiany. Odtworzyć uszkodzone bajty na fikcyjnym profilu i porównać po restarcie. To ryzyko, bez dowodu utraty danych właściciela.|
|P1 [Dashboard](../../iOS/Shared/Dashboard.swift#L10) i [Today](../../iOS/App/Today.swift#L169)|Misje i zwykłe zadania mają różnych właścicieli. Widżet może przedwcześnie ogłosić ukończenie.|Najpierw ograniczyć obietnicę do misji. Zdefiniować niemutowalny zestaw pól dnia z datą i stanem odczytu, bez pytań zdrowotnych.|
|P1 przed zmianą tytułów [Health.swift](../../iOS/App/Health.swift#L23)|Tekst pełni funkcję klucza. Zmiana nagłówka może ukryć zapis.|Zamrozić tytuły do próby jawnej migracji, uwzględnić dwóch kandydatów i nieznany wpis.|
|P2 [Player.change](../../iOS/App/Ascend.swift#L34)|Synchroniczne Disk.run na MainActor i odświeżenie wszystkich osi czasu przy notify. Nie rozróżnia przyczyny w błędzie.|Zmierz oczekiwanie przy konflikcie zanim zmienisz współbieżność. Logować rodzaj błędu bez danych. Po skutecznej zmianie sygnalizować tylko dotknięte rodziny.|
|P2 [Root](../../iOS/App/Ascend.swift#L54)|Liczbowe znaczniki i trasy rozproszone między Player i onOpenURL. Obcy cel może wrócić bez wyjaśnienia.|Wydzielić czysty parser oraz mapowanie tras, pozostawiając tagi i niezależne stosy. Próby z błędnym ID i otwartym szkicem.|
|P2 [Academy](../../iOS/App/Learning.swift#L186)|Brak indeksu i prawdziwy brak treści wyglądają podobnie. Wzrost katalogu powiększy koszty pełnego skanu.|Rozróżnić błąd, pustą kategorię i indeks. Zachować oddzielne pliki lekcji. Próba syntetyczna 1×/5×/10×, czas otwarcia oraz alokacje.|
|P2 [SkillCamera](../../iOS/App/SkillCamera.swift#L139)|Pięć centrów ogranicza rozszerzenie grafu. Relacje tematyczne i wymagania mają różną semantykę.|Najpierw symulować geometrię ósmej dziedziny poza produkcją. Test unikatowości, osiągalności, etykiet i punktów dotyku.|
|P2 [Lesson](../../iOS/App/Lesson.swift#L274)|Pełne kodowanie dziennika przy zmianie odpowiedzi może obciążać pisanie.|Profiluj serie wpisywania i opuszczenie aplikacji. Ewentualny bufor musi obsłużyć przejście w tło.|
|P3 [EditorialStore](../../iOS/App/Editorial.swift#L4)|Suma plików nie opisuje szczytowej pamięci.|Zachować resolver, cache i tekstowy fallback. Testować koszt rzeczywiście dekodowanych wariantów. Patrz [pomiary](24-PERFORMANCE.md).|

## Granice zmian

Zachować dwie odpowiedzialności Player i Academy. Wydzielać adapter zapisu, konstrukcję widoku dnia i parser URL na granicach pokrytych testami. Nie wprowadzać hurtowo SwiftData, nowego silnika mapy, globalnego store, sieci, płatnej synchronizacji ani Liquid Glass. Nowe API spoza iOS 17 wymaga osobnego uzasadnienia i wariantu bazowego. Dla odtwarzalnych testów przekazywać datę, katalog, suite oraz dane wejściowe jawnie. [Testy](../../iOS/Tests) modelu nie weryfikują ścieżki Keychain na podpisanym urządzeniu.

Zewnętrzne źródła pozostają opcjonalnymi odnośnikami. Brak internetu nie może blokować treści pakietu, wykonania ani odczytu stanu. Eksport ma pomijać wrażliwe pola domyślnie. Przed rozbudową ochrony sprawdzić dostęp przy blokadzie, odzyskanie po zmianie urządzenia i brak jawnych notatek w logach. Nie wykonano testu odtwarzania prywatnego backupu.
