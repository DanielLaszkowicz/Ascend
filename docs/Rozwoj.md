# Od prywatnego planu do społeczności

## Stan pierwszej wersji

Właściciel ma jedną lokalną bazę i sam decyduje, które elementy zostaną użyte do publikacji. Aplikacja nie zakłada publicznego profilu, nie wystawia serwera do sieci ani nie wysyła postów. Poniższe rozszerzenia to propozycje do oceny po własnym sezonie.

## Dlaczego taka kolejność

| Tygodnie | Główna decyzja | Materiał do oceny |
|---|---|---|
| 1–4 | Co działa w zwykły dzień pracy? | Seria bazowa, koszt i czas posiłku, nagranie sprzedażowe, wymiary ubrań |
| 5–8 | Który wygląd umiem powtórzyć sam? | Brief dla fryzjera, paleta produktów, dwa zestawy, trzy zdjęcia i opis |
| 9–13 | Co zmienia przebieg rozmowy lub odbiór materiału? | Liczba propozycji, wynik własnej próby, klip pokazowy, pytania o zgryz i powieki |
| 14–18 | Do czego ludzie chcą wracać? | Dwa otwarcia filmu, pytania od widzów, spotkania z wzajemnym zainteresowaniem, koszt noszenia ubrania |
| 19–22 | Co naprawdę kosztuje czas i pieniądze? | Przykład wyniku sprzedaży, plan rozmowy o stawce, wariant bez ingerencji, dwie opinie i koszt przerwy jeśli rozważasz zabieg |
| 23–26 | Co zasługuje na miejsce w portfolio? | Miniseria, dowód umiejętności zawodowych, ocena po pokazie i plan na kolejny kwartał |

### Trzy ścieżki przez graf

- Kadr bazowy **01** → kierunek fryzury **07** → układanie **13** → powtórka portretu **37** → makijaż na nagraniu **52** → ciągłość między ujęciami **70**.
- Głos **03** → swoboda **12** → potrzeby **25** + pomiar **26** → oferta **28** → obiekcja **38** → język klienta **42** → dwie potrzeby **53** → powrót do oferty **54** → dowód wyniku **57**.
- Pytanie o zabieg **34** → osobne wątki powieki **35** i zgryzu **36** → porównanie implantu **55** i genioplastyki **56** → możliwy czas wyłączenia z pracy **58** → opieka **61** → koszt **64** + dochód **65** → decyzja lub odroczenie **66**.

To wybrane powiązania. Pełne listy poprzedników i kolejnych tematów są w aplikacji oraz Atlasie.

## Rozbudowa po użyciu w praktyce

1. **Po dwóch tygodniach** sprawdź, które zadania przekładasz i czy powodem jest brak czasu, materiałów lub niejasny efekt. Zachowaj najkrótszy działający wariant. Kandydat do rozbudowy to powtarzalne zadania i osobne harmonogramy dla dni pracy i wolnych.
2. **Po pierwszej serii** sprawdź, gdzie gubisz kontekst przy zdjęciach. Dopiero wtedy dodaj preset odległości, oświetlenia i kadrowania, wykres kosztów oraz eksport wybranych obserwacji bez zdjęć. Warto uwzględnić korektę lub wycofanie wniosku.
3. **Po pierwszych 90 dniach** wybierz kilka materiałów, które korzystnie zmieniły decyzję. Opracuj instrukcję z kontekstem, budżetem, czasem, przeciwwskazaniami i przykładem niepowodzenia. Przy każdej tezie zapisz datę weryfikacji, źródło pierwotne oraz powód ponownego sprawdzenia.
4. **Po 26 tygodniach** utwórz odrębną, pustą publikację i ręcznie przepisz do niej wybrane instrukcje. Nie kopiuj katalogu prywatnego. Każdy materiał ma mieć zgodę na publikację, prawa do zdjęć i jawną informację o interesie komercyjnym.
5. **Przed pilotażem dla dorosłych** zaprojektuj oddzielną usługę z kontami, izolacją danych, możliwością usunięcia konta, moderacją i kontrolą widoczności. Zrezygnuj z rankingów twarzy. Przy treściach o operacjach zaplanuj weryfikację przez właściwego specjalistę. Ustal sposób zgłaszania niebezpiecznych porad, presji zakupowej, nękania i naruszeń prywatności. Nie otwieraj do internetu tej lokalnej wersji.
6. **W pilotażu** zacznij od publicznych instrukcji bez zdjęć uczestników. Przykładami mogą być sesja w jednym świetle, test kroju spodni i scenka sprzedażowa. Sprawdź, ilu uczestników kończy ćwiczenie, potrafi samodzielnie odtworzyć efekt oraz wie, kiedy odpuścić. Dopiero po ocenie kosztu moderacji zdecyduj o następnej edycji.

## Architektura

- `server.py` korzysta ze standardowej biblioteki Pythona. Nasłuchuje na `127.0.0.1:18421`, udostępnia wyłącznie drzewo `public` oraz lokalne interfejsy odczytu i zapisu. Zapis pliku stanu ma kontrolę numeru rewizji i atomową zamianę. Nie ma rejestracji, serwera poczty, SDK analitycznych ani zewnętrznego API do analizy twarzy.
- `public/content/base.json` zawiera 26 tygodni i 78 tematów. `requires` wskazuje wcześniejsze tematy. `steps` zawiera kroki i instrukcje. `cards` i `products` wiążą tematy z materiałami i przykładami produktów. Karty mają listę `sources`. Nie zmieniaj istniejących identyfikatorów podczas rozbudowy bazy. Mapa, dziennik i historia zadań korzystają z tych samych identyfikatorów.
- `public/app.js` obsługuje nawigację, terminarz, edycję i import. `public/map.js` oblicza położenia węzłów, skalę i przesuwanie. `public/style.css` odpowiada za układ. Fonty i ikony z licencjami są w `public/assets`. Nie ma etapu budowania zależnego od npm.
- Rozszerzenia nałożone przez użytkownika są w `state.json`, dzięki czemu aktualizacja katalogu startowego nie usuwa wpisów. Zmienne środowiskowe `DANNY_DATA` i `DANNY_PORT` pozwalają uruchomić oddzielny profil testowy z osobnym folderem i portem. Nie uruchamiaj dwóch serwerów zapisujących do tego samego folderu.
- Atlas i grafika w folderze docs to migawki pierwszego wydania. Eksport w aplikacji pozwala pobrać aktualne SVG. U ręcznie dodanych pozycji nie ma weryfikacji redakcyjnej. Po większej zmianie bazy przetestuj relacje, podgląd mapy, linki, ceny i obsługę pustych pól.

