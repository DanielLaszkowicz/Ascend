# Kamera i przybliżanie

SkillCamera przechowuje środek w jednostkach świata. Projekcja odejmuje środek, mnoży różnicę przez skalę i dodaje środek widocznego obszaru nad panelem. Funkcja world odwraca te operacje. Pozycja panelu i obszar przewidziany dla grafu zależą od skali. Kamera ogranicza skalę do 0,25–1,25.

| Skala | Kompozycja |
|---|---|
| 0,25 | Pięć dziedzin, punkty, rozgałęzienia, ewentualne ostatnie zaznaczenie |
| 0,60 | Dziedzina, trzy podkategorie, symbole, ścieżka edukacyjna |
| 1,00 | Wybrany obiekt, narożniki, do czterech powiązań, panel materiałów |

Punkty docelowe wylicza SkillLayout na podstawie rozmiaru płótna i identyfikatorów aktywnego kontekstu. Interpolacja smoothstep 0,30–0,60 oraz 0,65–1,00 dotyczy kompozycji węzłów. Widoczność opisów i grafik ma osobne progi. Zmiana logicznego poziomu w czasie gestu ma histerezę. Panel SwiftUI reaguje na zmianę poziomu. Współrzędne i dotyk są obliczane dla tej samej pozycji prezentacyjnej. Zmiany postępu nie przeliczają położenia węzłów.

Podczas gestu dwoma palcami punkt sprzed zmiany skali jest przenoszony pod nowy środek gestu. Dodatkowa kompensacja uwzględnia zmianę pozycji wybranego punktu podczas przejścia między kompozycjami. Na końcu gestu działa bliskie przyciąganie z tolerancją 0,023 i ograniczenie wychylenia. Przesunięcie jednym palcem ma krótkie wyhamowanie. W trybie ograniczenia ruchu kamera przechodzi bez lotu i bez bezwładności.

Trasy są łamanymi ortogonalnymi. Przy stałej skali i układzie punkty trasy są przenoszone z kamerą. Zmiana skali lub kontekstu unieważnia pamięć geometrii. Tło pod motywami i tekstem maskuje linie. Aktywna droga jest grubsza i pomarańczowa, powiązania dodatkowe przerywane. Rysunki i teksty są buforowane. Kosztowne malowanie ilustracji pomija obiekty poza widokiem.
