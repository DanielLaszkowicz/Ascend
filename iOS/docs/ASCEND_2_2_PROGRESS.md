# Ascend 2.2 • przebieg
1. Audyt wersji 2.1.1. W centralnej zakładce działa Summit na tle Peaks. World prezentuje zależności programu. Zachowujemy World i nawigację do TopicScreen. Do odczytu służą istniejące Journal, ProgressData i katalog Academy. Dostępnych jest 74 rysunków w manifestach Editorial2A. Załącznik zawiera specyfikację tekstową, brak trzech obrazów referencyjnych. Układ oparto na współrzędnych sekcji 11–13.
2. Powstał deklaratywny graf z hierarchią, przypisaniem materiałów i relacjami. Pierwszy zakres obejmuje Karierę. Przygotowano trzy przezroczyste ilustracje z osobnymi oryginałami.
3. Przygotowano układ referencyjny Kariera, Sprzedaż, Obiekcje cenowe i kontekstowe panele.
4. SkillCamera i SkillLayout odpowiadają za projekcję i klatki kluczowe. Gesty korzystają z UIKit, lot kamery z CADisplayLink.
5. SkillMap rysuje w Core Graphics siatkę, gałęzie i ilustracje. Trwa pierwsza weryfikacja na symulatorze.
6. Dla pięciu obszarów zmapowano 74 kompetencje, 15 gałęzi, 78 tematów i 30 kursów. Pierwsze zrzuty 25–100% pokazały nakładanie ikon na etapie 80%. Skorygowano wygaszanie i przebieg połączeń.
7. Dodano arkusze szczegółów, warstw, listy i wyszukiwarki, przejścia do programu, kursów i edytora planera oraz opcjonalne skillID.
8. Po oględzinach skorygowano przewody, pozycję zaznaczenia i zanik nieaktywnych symboli. Po zaobserwowaniu długiego rysowania w DEBUG wprowadzono przygotowanie symboli między gestami i pamięć tras przy przesuwaniu. Zapisano nagranie symulatora, zrzuty, pomiary czasu draw i wynik kontroli podpisu aplikacji wraz z rozszerzeniem.
9. Zamknięto dokumentację i lokalny checkpoint. Przeszły cztery zestawy testów skryptowych, oba scenariusze XCUITest oraz ponowna kontrola gestu po korekcie podpisu gałęzi. Wersja jest lokalna. Nie wykonano publikacji ani instalacji na urządzeniu.
