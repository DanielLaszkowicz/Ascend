# Ascend 2.1.1 • Dzisiaj i Odkrywaj

Kolejnym planowanym etapem jest **Ascend 2.2 — Interactive Skill Map**. Prace nad mapą nie wchodzą w zakres tego wydania.

## Architektura i zapis

SwiftUI, iOS 17+, dane lokalne. Root udostępnia Player i Academy. Shared/Plan.swift zawiera harmonogram programu i ProgressData, wspólny dla aplikacji i WidgetKit. Punkty XP zależą od liczby unikalnych wykonanych kroków. Dodanie do planu, przeczytanie lekcji, quiz i wykonanie ćwiczenia nie naliczają misji ponownie. Nie zmieniano struktury mapy, Zdrowia ani Profilu.

App/Learning.swift utrzymuje Journal w dotychczasowym magazynie ascend.learning.v1. Zawiera rekordy kursów i opcjonalny DayBook. Nowe pola są opcjonalne, aby starsze dzienniki pozostały czytelne. Błąd dekodowania wstrzymuje zapis. Zakładki artykułów korzystają z wcześniejszego klucza bookmarks. Katalog Academy, teksty, quizy i grafiki są dostępne lokalnie. Otwieranie zewnętrznych źródeł wymaga sieci.

## Czytanie, praktyka i ukończenie

W 2.1 pasek pobierał bieżące przesunięcie, status opierał się na flagach, a nagłówek zastępował brakujący numer rozdziału jedynką. Po powrocie na początek można było jednocześnie widzieć przeczytany kurs i pusty pasek.

- Record.lastReadingPosition to miejsce powrotu do tekstu. readingProgress korzysta z najdalszej zapisanej pozycji. Po przeczytaniu lub ukończeniu zwraca 1, także dla starego rekordu z pustą pozycją. Czytnik zapisuje po przerwie w przewijaniu, przy wyjściu i zmianie aktywności aplikacji.
- readingCompleted uwzględnia wcześniejszy odczyt, odwiedzenie rozdziałów i świadome oznaczenie materiału pod tekstem. Sam skrót do podsumowania nie zalicza brakujących rozdziałów. Dotychczasowe zapisy z pełnym postępem są interpretowane jako przeczytane. Nie da się odtworzyć dawnego maksymalnego postępu, jeśli 2.1 zachowało wyłącznie niższą pozycję i nie ustawiło flagi przeczytania.
- Praktyka korzysta z practiced i daty wykonania, a wpis practice-<kurs> przechowuje termin. Quiz ma własną historię podejść, quizStatus oznacza odnotowany wynik. courseCompleted wynika z daty potwierdzenia ukończenia kursu. Tak jak wcześniej użytkownik może świadomie zamknąć kurs bez zaliczania osobno każdej aktywności. Licznik ścieżki uwzględnia tylko ukończone kursy.
- W spisie treści można potwierdzić rozpoczęcie od nowa. Reset obejmuje lekturę i ukończenie, pozostawia ćwiczenie, wyniki, notatki oraz zakładki.

## Odkrywaj

Courses.swift i Lesson.swift korzystają z tego samego rekordu. Karta kontynuacji wyświetla etap, pozostały czas i rozdział albo pierwszą instrukcję ćwiczenia, quiz bądź podsumowanie. Skrót ćwiczenia pochodzi z materiału kursu, wczytanego do indeksu przez learning/build.py. Ponowne czytanie jest dostępne w Powtórkach i bibliotece.

Lista propozycji powstaje przy wejściu, odświeżeniu lub zmianie preferencji. Wyklucza bieżący kurs, rozpoznane przeczytane materiały i negatywnie ocenione propozycje. Po trzech sesjach w ciągu trzech dni karta ustępuje miejsca innym w rankingu. Wyświetlenie szacujemy po 0,8 s obecności w leniwie ładowanej liście, maksymalnie raz na sesję. Nie jest to pomiar czasu patrzenia na ekran. Ranking uwzględnia cele, aktywną ścieżkę, zaplanowaną praktykę i zainteresowania. Preferuje inne kategorie i grafiki w kolejnych kartach, kiedy są dostępne.

## Dzisiaj

Planner.swift buduje migawkę dnia. Today.swift, DayEditor.swift i DayExtras.swift prezentują plan i obsługują zmiany. Wskazany priorytet ma pierwszeństwo. Automatyczny wybór faworyzuje zadania z planu, porę, budżet czasu, tryb, cele oraz dzień pracy lub wolny. Uzasadnienie jest dostępne w menu. Dodatkowy kurs jest oznaczony jako propozycja. Wybór kursu jako priorytetu sam nie tworzy zobowiązania. Dopiero dodanie tworzy wpis learn-<etap>-<kurs> lub używa istniejącego ćwiczenia. Ten sam etap kursu ma jeden termin. Dodanie go na inną datę przesuwa termin.

Nagłówek sumuje oczekujące wiersze z dodatnim czasem. Dla nieznanych wartości pokazuje dolną granicę albo brak oszacowania. Widok tygodnia używa tej samej listy co plan. Pusta data nie ma znacznika, zaplanowana ma obrys, częściowo wykonana ma fragment pierścienia, zakończona ma pełne koło. Dla zaznaczonej daty wskaźnik jest ciemny na pomarańczowym tle.

Misje pochodzą z bazy programu. Ich nazwy w planerze uproszczono dla trzech wpisów. Nie ma globalnej zamiany tekstu w zadaniach własnych. Przy tworzeniu nowej agendy inne dostępne kroki wyprzedzają powtórki z wczoraj. Gdy wszystkie są powtórkami, wybierany jest jeden kolejny krok, z uwzględnieniem jawnie wskazanego celu. Zachowano już zapisane harmonogramy. Przy pojedynczym dostępnym kroku może on wrócić.

Na dziś utrwala dwa identyfikatory na dzień. Pierwszy wybór uwzględnia cel, drugi preferuje inną interesującą kategorię. Otwarcie i świadome oznaczenie jako przeczytane są oddzielnymi zdarzeniami. Biblioteka prowadzi do krótkich lekcji.

## Wygląd i wydajność

Zachowano Design.swift, DS, Plate, CourseTile, ciemne powierzchnie, kolory, native TabView i dolną krawędź przewijania. Pozostawiono dotychczasowe rozmiary grafik. Bank Editorial2A zawiera 74 rysunki z wariantami 2× i 3×. EditorialStore buforuje obrazy do 12 MiB. Nie powstały nowe grafiki. Systemowy sygnał dotykowy towarzyszy wybranym zmianom, a animacje respektują ograniczenie ruchu. Podział ekranu na mniejsze widoki usunął błąd czasu sprawdzania typów Swift. Odświeżanie listy nie losuje na nowo rankingu. Zapis dziennika nadal koduje lokalny JSON na głównym wątku, co warto zmierzyć przy wieloletniej historii.

## Weryfikacja

- Kompilacja Debug dla symulatora i fizycznego iPhone’a zakończona powodzeniem. Podpis pakietu urządzenia wraz z rozszerzeniem przeszedł kontrolę codesign. Podczas tych prac nie aktualizowano telefonu.
- Tests/check-planner.sh, Tests/check-learning.sh, Tests/check-art.sh i testy Shared/Plan.swift z Tests/main.swift przeszły. Zakres obejmował 30 kursów, 98 pytań, 688 bloków, 31 krótkich lektur, katalog 74 ilustracji, 89 artykułów, 182 dni, 234 kroki programu, 78 tematów mapy, zachowanie XP i widżetów. Dodatkowe przypadki obejmowały cofnięcie pozycji, reset lektury, przywrócenie zapisu, filtry rankingu, wszystkie statusy nagłówka, podwójne dodanie kursu, praktykę, dobór artykułów, priorytet wieczorny, zmianę miesiąca i czasu w strefie Europe/Warsaw.
- XCUITest na iPhonie 16 Pro Max z iOS 27.3. Pierwszy udany przebieg Polish2 objął testEditorial, testRoutineDay, testToday i testPolish. Wynik 4/4 w 263,5 s. Po korekcie dolnej krawędzi i tytułu kolejne uruchomienie Polish3 objęło testPolish i nowy testReadStatus. Wynik 2/2 w 93,5 s. Łącznie pięć różnych testów, jeden uruchomiony ponownie. Nie uruchamiano całego zestawu projektu po ostatniej zmianie.
- Sprawdzono lekturę od rozdziału 3, powrót przez Dzisiaj po restarcie, ćwiczenie, quiz i wykonanie z planu. Na zrzucie ukończenia widoczny jest postęp ścieżki 1/10. W osobnym teście stary rekord kursu o koszuli zawierał flagę przeczytania i zerową pozycję. Karta otwierała ćwiczenie i zachowała status po cofnięciu do rozdziału 1 oraz ponownym uruchomieniu. Testy korzystają z odizolowanych dzienników nauki.
- Kontrola wizualna objęła pusty, rozpoczęty i ukończony plan, opcjonalny oraz dodany kurs, różne etapy lektury, koniec ścieżki i ukończoną bibliotekę. Na ekranach pomocniczych pod paskiem prześwitywał tekst. Zastosowano tę samą systemową krawędź przewijania co w Odkrywaj. Po zmianie sprawdzono ponownie bibliotekę oraz ostatni wiersz ścieżki.
- W końcowych logach kompilacji nie stwierdzono ostrzeżeń kompilatora Swift. Xcode raportował pominięcie ekstrakcji metadanych AppIntents w symulatorze. Środowisko testowe zgłaszało też zdublowane systemowe klasy dostępności i brak ścieżki debuggera. Nie zablokowało to testów.

## Granice weryfikacji

Nie przeprowadzono testu na fizycznym telefonie, pomiarów Instruments, ręcznego odsłuchu VoiceOver ani testu doręczania powiadomień. Nie oceniano siły haptyki na urządzeniu. Zmianę daty sprawdzono w logice kalendarza i przejrzano obsługę zdarzeń systemowych, bez oczekiwania na rzeczywistą północ. Testowanie korzystało z lokalnych danych, bez wymuszenia trybu samolotowego. Widżet odzwierciedla kroki programu, a nie prywatne zadania i przesunięcia planera. Czas lektury, quizu i podsumowania jest szacunkiem. Rejestr odczytu nie potwierdza zrozumienia treści.

Projekt i katalog roboczy nie są repozytoriami Git. Lokalny punkt kontrolny obejmuje dokumentację, źródła, testy i galerię. Nie publikowano projektu.

## Porównanie ekranów

Sprawdzono symulatory iPhone’a 16 Pro Max, iPhone’a 17 i iPhone’a SE trzeciej generacji przy standardowym i powiększonym tekście. Widok priorytetu adaptuje tytuł pierwszej automatycznej misji do szerokości. Na SE krótki wariant „Zdjęcia do porównań” przy standardowym tekście przywraca widoczność przycisku nad paskiem. Przy dużym tekście część treści wymaga przewijania. Galeria zawiera również ujęcia z poprzedniej wersji i pośrednich przebiegów kontroli wyglądu.
