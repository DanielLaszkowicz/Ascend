# Kamera i przybliżanie · 2.2.1

`SkillLayout.shared` wyznacza raz położenia 94 węzłów. Płótno leży pomiędzy nagłówkiem a panelem. Jego rozmiar uwzględnia już bezpieczne obszary. Punkt na ekranie ma współrzędne `środek płótna + (punkt świata − środek kamery) × skala`. Transformacja odwrotna służy do zakotwiczenia gestu.

| Poziom | Co widać |
|---|---|
| Cała mapa, poniżej 0,37 | Pięć dziedzin, rozgałęzienia i punkty informacyjne. Nazwa dziedziny może wskazywać ostatnią ścieżkę. |
| Obszar | Ilustracje gałęzi i symbole tematów. Dotknięcie gałęzi odsłania dodatkowe podpisy, jeśli jest miejsce. |
| Temat, od 0,825 przy wybranym temacie | Tytuł i narożniki, rodzic i maksymalnie trzy kolejne powiązania. |

Dopasowanie używa mniejszego z ilorazów dostępnej szerokości i wysokości przez odpowiedni wymiar treści. Margines uwzględnia wielkość grafik w punktach ekranu. Maksymalna skala wynosi 1,25. Przy powrocie do całej mapy minimalna skala zależy od rozmiaru płótna.

`SkillCamera.choice` przechowuje identyfikator świadomego wyboru. `presented` określa treść dla danej skali. Oddalenie tematu przenosi panel na dziedzinę, następnie na całą mapę. Przybliżenie bez wcześniejszego wyboru nie przypisuje automatycznie tematu. Współrzędne wybranego obiektu pozostają stałe. Pozycje opisów relacji w dużym przybliżeniu są wyliczane z góry względem tego obiektu. Dane relacje pochodzą z grafu. Każdy identyfikator występuje najwyżej raz w jednej klatce. Przejście rozkłada wygaszanie w czasie, żeby pośredni kadr nadal zawierał kontekst.

Gest dwoma palcami bierze kamerę z początku gestu, łączną zmianę skali i aktualny środek palców. Zmiana wysokości panelu przesuwa początek projekcji. W trakcie gestu kamera kompensuje tę różnicę. Ograniczenia przy krawędzi chronią widoczność wybranego obszaru. Po puszczeniu następuje co najwyżej korekta środka. Skala nie przeskakuje do najbliższego poziomu. Przesunięcie jednym palcem ma niewielki sprężysty opór na granicy.

Jedna animacja może działać naraz. Rozpoczęcie gestu odłącza poprzedni CADisplayLink. W trybie ograniczonego ruchu dopasowanie jest natychmiastowe. Celownik dopasowuje bieżący kontekst, a przy już dopasowanym kadrze wraca do całości. Przytrzymanie zapewnia skrót do całej mapy i ostatniego tematu.

Linia ciągła przedstawia hierarchię, pomarańczowa oznacza aktywną drogę, przerywana oznacza powiązanie. Widok ogólny pomija długie skróty. W drugim rzędzie symboli przewód przechodzi przez przerwę między ikonami. Maski chronią tytuły i obrazy. Te same prostokąty sterują rysowaniem, dotykiem i dostępnością.
