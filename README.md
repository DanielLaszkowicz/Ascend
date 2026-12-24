# Ascend

Plan dnia, kursy i ścieżki rozwoju. Aktualny cel projektu to **iPhone 16 Pro Max**. Projektowanie, implementacja i testy interfejsu dotyczą wyłącznie tego modelu. Obsługę pozostałych rozmiarów ekranu odkładamy do osobnego etapu.

## Aplikacja iOS

Otwórz [projekt Xcode](iOS/Ascend.xcodeproj), wybierz schemat Ascend i iPhone 16 Pro Max. Instrukcje dotyczące podpisywania i widżetów znajdziesz w [dokumentacji iOS](iOS/README.md).

- [Stan wersji 2.1.1](iOS/docs/ASCEND_2_1_1_CHECKPOINT.md)
- [System wizualny](iOS/docs/DESIGN_SYSTEM.md)
- [Planer](iOS/docs/DAILY_PLANNER.md)
- [Katalog kursów](iOS/docs/COURSES.md)

## Historia projektu

Historię odtworzono z lokalnej wersji webowej i sześciu zachowanych archiwów iOS. Daty commitów wskazują moment importu. Numer 3.0 dotyczy systemu ilustracji.

| Tag | Zakres |
| --- | --- |
| web-mvp | Lokalna aplikacja na Maca |
| ios-2a | Pierwszy zachowany projekt iOS, WidgetKit i ilustracje |
| ios-blocks | Pionowe bloki w Odkrywaj |
| illustrations-3.0 | Grafiki Retina i manifest |
| v2.0.0 | Kursy, ścieżki, ćwiczenia i quizy |
| v2.1.0 | Planer i wspólne komponenty |
| v2.1.1 | Postęp, rekomendacje i poprawki interfejsu |

## Testy i treści

Z katalogu głównego uruchom na Macu z Xcode

```sh
bash iOS/Tests/check-learning.sh
bash iOS/Tests/check-planner.sh
bash iOS/Tests/check-art.sh
```

Pliki źródłowe kursów znajdują się w `learning/`. Polecenie `python3 learning/build.py` odtwarza katalog w `iOS/App/Academy/`. Do katalogu Art dołączono grafiki używane przez generator z odpowiedniego wydania aplikacji.

---

# Danny Ascending

Prywatny sezon 01 • 21 grudnia 2026 • macOS

## Jak wejść

Otwórz **START.command** dwuklikiem. Otworzy się [Drzewo rozwoju](http://127.0.0.1:18421/). Jeśli serwer już działa, polecenie tylko otworzy stronę. Na czas pracy zostaw otwarte pierwsze okno Terminala. Zakończ serwer skrótem Ctrl+C w oknie, które go uruchomiło. Alternatywnie wejdź w Terminalu do katalogu projektu i wykonaj `/usr/bin/python3 -B server.py --open`.

Program korzysta z Pythona 3.9 lub nowszego, przeglądarki i narzędzia sips z macOS do odczytu HEIC. Działa na jednym komputerze. Do planu, galerii i podstawowej bazy nie potrzeba internetu. Sieci wymagają RSS i zewnętrzne odnośniki.

## Pierwsze 30 minut

1. **15 min • Facecard**. Przy oknie ustaw aparat na wysokości oczu. Zrób przód, lewy i prawy półprofil oraz oba profile, bez filtrów. Stań kilka kroków od aparatu i zapisz odległość. W [Galerii](http://127.0.0.1:18421/#gallery) wybierz pliki oraz nazwę każdego ujęcia. Nie musisz publikować ani wysyłać tych zdjęć.
2. **10 min • Styl**. Zrób kadr od butów po głowę w zestawie, w którym zwykle wychodzisz. Zaznacz „Outfit”. Zapisz, gdzie ubranie przeszkadza w chodzeniu i siadaniu.
3. **5 min • Sales**. Nagraj w dyktafonie pół minuty fikcyjnej oferty. Odsłuchaj końcówkę. Wpisz w [Dzienniku](http://127.0.0.1:18421/#journal) sekundę, w której przestajesz wyraźnie mówić, i jedno lepsze zdanie. Aplikacja nie przechowuje nagrań audio.

W profilu na dole menu wpisz swój cel na miesiąc. Dobra pierwsza miara to np. dwa gotowe zestawy do wyjścia, jeden portret i trzy nagrane odcinki jednej serii. Ty wybierasz, co jest ważne.

## Codziennie i raz na tydzień

- Kliknij nazwę zadania, aby otworzyć instrukcję, albo kółko, żeby je oznaczyć. Lista pozostaje stała w obrębie dnia. Plus dodaje własną pozycję. Krok z dowolnego tematu możesz przypiąć na dziś.
- Każdego dnia program wybiera do trzech kroków z niezakończonych tematów z gotowymi zależnościami. Zaczyna od bieżącego tygodnia, potem nadrabia poprzednie. Jeśli jesteś z przodu, zaproponuje jeden krok na zapas. Własne zadania dotyczą dnia dodania. Po 26. tygodniu możesz nadal zamykać tematy.
- Na [mapie](http://127.0.0.1:18421/#map) przybliż fragment gładzikiem lub przyciskiem +. Od środka widać obszary, materiały i produkty, tematy, po trzy kroki i nazwy tematów. Klikaj punkty. Poprzedniki i następstwa zobaczysz w szczegółach tematu. Bez powiększania otwórz listę wybranego obszaru pod mapą. ⌘ K wyszukuje m.in. frazy „implant”, „blond”, „korektor”, „Hexum” i „SPIN”.
- [Blackpill](http://127.0.0.1:18421/#blackpill) zawiera bezpośrednie odnośniki do forum i szablony obserwacji. Porównuj odwracalne warianty, zmieniaj jedną rzecz, zapisuj wynik i jego ograniczenia. Aktywne próby pojawiają się w widoku dnia. Lista zadań mierzy wykonanie kroków. LTN i HTN to subiektywne etykiety z forów.
- [Feed](http://127.0.0.1:18421/#feed) dobiera cztery karty z bazy i odświeża publiczne nagłówki RSS. Zapisz wpis przez „Do bazy”. Znajdziesz go w zakładce „Własne”. Nie ma automatycznego pobierania postów z prywatnych społeczności ani powiadomień w tle przy zamkniętej aplikacji.
- W dzienniku licz maksymalnie jedną propozycję i jedną sprzedaż na rozmowę. Wskaźnik zamknięcia uwzględnia wpisy z wypełnioną liczbą ofert i sprzedaży. Zewnętrznych kont nie podłączono. Zasięg, zapisy i pozostałe liczby wpisujesz samodzielnie.
- W niedzielę wybierz jeden test do utrzymania i jedną rzecz do odpuszczenia. Zapisz następny krok i koszt. Serię zdjęć powtórz dopiero po zmianie, w podobnych warunkach. Oceniaj osobno światło, ubranie i zachowanie.

## Pieniądze i zabiegi

W katalogu „Zapisz” dodaje produkt do listy, a „Wpisz wydatek” zapisuje faktyczną kwotę. Po zakupie usuń zapis z listy, jeśli nie planujesz kolejnego. Cena zerowa i brak ceny mają różne znaczenie. Wydatki nie zmieniają automatycznie kwoty odłożonej w osobnym funduszu.

[Hardmaxxing](http://127.0.0.1:18421/#hard) rozdziela powieki, zgryz, implanty, brodę, wybielanie i pozostałe zagadnienia. Uzupełnij dwie kolumny wyceny, w tym koszt absencji i opieki, oraz ryzyka i alternatywy. Kosztorys nie inicjuje płatności. Przed wizytą otwórz „Kartę konsultacji” i użyj ⌘ P. Karty są materiałem do rozmowy z lekarzem. Możesz ukończyć cały plan bez zabiegu. Nie ma automatycznego scoringu twarzy ani kwalifikacji ze zdjęć.

## Pliki i prywatność

- **docs/Atlas.html** zawiera cały plan, indeksy i źródła. Otwiera się bez serwera. ⌘ F wyszukuje tekst. To migawka startowa, która nie zmienia się po zapisaniu prywatnego wpisu.
- **docs/Mapa.svg** to grafika wektorowa. Interaktywna wersja w aplikacji ma powiększanie, nawigację, aktualne powiązania i eksport.
- **public/konsultacja.html** oraz **docs/Konsultacja.md** są wersjami formularza do wydruku i edycji. **docs/Rozwoj.md** opisuje architekturę i kolejne etapy. **docs/Oprawa.md** zachowuje prompty ilustracji.
- Dane użytkownika są w `~/Library/Application Support/Danny Ascending`. W Finderze użyj ⇧⌘G. Plik `state.json` zawiera wpisy, nazwy zdjęć i ustawienia. Katalog `photos` przechowuje ich kopie JPEG po przeskalowaniu do maksymalnie 2400 px. Oryginały pozostają w źródłowym miejscu. Nie umieszczaj prywatnych zdjęć w `public`.
- Brak odrębnego hasła i szyfrowania aplikacji. Inna osoba w tej samej sesji Maca może otworzyć stronę. Uprawnienia i kopie systemowe są zależne od ustawień komputera. Profilem i notatkami zarządzaj w jednej karcie. Przy konflikcie wersji nowszy zapis jest chroniony, a niezapisane zmiany w starszej karcie trzeba powtórzyć po odświeżeniu.
- Aby wykonać pełną kopię, zatrzymaj serwer i skopiuj katalog danych do prywatnego miejsca. Aby przywrócić, zachowaj bieżącą wersję osobno i umieść kopię w tym samym miejscu przy zatrzymanym serwerze. Eksport JSON pomija obrazy, lecz zawiera treść notatek. Nie wysyłaj go publicznie.
- Kanały RSS to Mr. Vintage, Szarmant, Styleforum, FashionBeans, HubSpot Sales i Social Media Examiner. Przy otwartej aplikacji następuje pobranie przy pierwszym użyciu danego dnia. W profilu można je wyłączyć. Serwisy otrzymują standardowe zapytania sieciowe, bez zdjęć i dziennika. Błędy kanału pozostawiają poprzednie nagłówki. Wpisy forów w bibliotece wybrano ręcznie.


## Drzewo rozwoju
Mapa to ekran startowy. Wybierz emblemat, aby otworzyć ścieżkę, lub gwiazdę na dużym ekranie, aby przeskoczyć do tematu. W kolumnie z zadaniami plus zalicza krok. Kliknij haczyk, aby go cofnąć. Za jeden wykonany krok otrzymujesz 10 XP, a co 100 XP awansujesz. Punkty wynikają z historii wykonanych kroków. W ścieżce obowiązuje kolejność zależności, w Planie rozwoju możesz ją zmienić. Przycisk „Pełny graf” prowadzi do widoku wszystkich połączeń z eksportem SVG. Menu w lewym górnym rogu prowadzi do całej aplikacji.

Wybierz „Śledź misję” przy dowolnym nieukończonym temacie. Lista pokaże jego wymagania, również z innych ścieżek. Wspólny krok jest liczony jednokrotnie. „Kontynuuj” otworzy najbliższy dostępny temat prowadzący do celu. Aktywny cel zapisuje się w profilu, a ostatni odwiedzony temat w pamięci danej przeglądarki. Po zamknięciu tematu ekran nagrody wymieni nowe dostępne misje. Pełny graf pokazuje wszystkie zależności, widok obszaru tylko wewnętrzne, a połączenia gwiazd głównego ekranu grupują tematy w konstelacje.
