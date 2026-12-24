# Redakcja kursu

Zacznij od decyzji, którą czytelnik będzie umiał podjąć. Pokaż ją w konkretnej sytuacji. Wyjaśnij mechanizm, pokaż kontrprzykład, ograniczenie, możliwy błąd i sposób sprawdzenia efektu. W każdym rozdziale wprowadź nową obserwację. Usuń akapit, jeżeli jego usunięcie niczego nie zmienia.

## Źródła i wiarygodność

Sprawdź publikację u wydawcy, autora, wersję, ewentualne korekty oraz zakres wniosku. Przy pracy z badaniami oddziel wynik dla badanej grupy od własnej interpretacji. Przykład handlowy służy ćwiczeniu decyzji. Opis produktu jest deklaracją producenta. Nie wyciągaj z rozmów na forum wniosków klinicznych. Porady dotyczące chorób, leków i zabiegów wymagają dodatkowej kontroli specjalisty.

Pliki źródłowe w learning mają format opisany w pliku format. Wiersz zaczynający się od # otwiera rozdział. Pusty wiersz nie tworzy bloku. Każdy akapit trafia do osobnego bloku. Zapis „Błąd|treść” lub „Przykład|treść” wyróżnia fragment. Linia ! zawiera jeden wniosek, * zadanie z czasem i kryterium, ? pytanie z odpowiedziami i numerem rozdziału, @ dane publikacji. Prawidłowa odpowiedź w pliku tekstowym jest pierwsza. Przy publikacji pozycje są mieszane deterministycznie.

1. Przydziel trwały identyfikator kursu. Dodaj ścieżkę w learning/build.py albo rozszerz zakres istniejącej. Sprawdź kategorię, cel, kompetencje oraz kolejność. Zmieniając treść, zachowaj kolejność istniejących rozdziałów lub przygotuj migrację ich identyfikatorów.
2. Przygotuj 3–6 rozdziałów i 900–1800 słów albo 5–9 rozdziałów i 2200–3600 słów. Czas wynosi liczbę słów w treści bloków podzieloną przez 195, zaokrągloną w górę. Zadanie trwa 3–10 minut. Quiz nie wchodzi do tego rachunku.
3. Dobierz motyw zgodnie z docs/DISCOVER_DESIGN_SYSTEM.md. Przygotuj PNG 570 × 570 px w learning/Art. Na potrzeby ponownego złożenia biblioteki można tam skopiować gotowe ilustracje z App/Academy.
4. Sprawdź pytania z drugą osobą, porównaj jakość błędnych odpowiedzi i trafność powrotu do rozdziału. Przejrzyj przypisania źródeł. Przed włączeniem nowej publikacji wpisz jej faktyczną datę kontroli w rejestrze. Brak danych oznacza pozostawienie kursu w szkicach.
5. Z katalogu nadrzędnego zawierającego iOS i learning uruchom kolejno poniższe polecenia. Pełny przebieg jest obowiązkowy przed wydaniem. Opcja --preview jest przeznaczona do pracy na części biblioteki.

```sh
python3 learning/build.py
python3 learning/audit.py
bash iOS/Tests/check-learning.sh
```

Treść jest przygotowywana przed wydaniem. W aplikacji nie ma generowania na żywo ani płatnego API. Tekst z modelu wymaga tego samego przeglądu co każda inna propozycja.

Rejestr learning/review.json łączy dokładne adresy URL z datami weryfikacji. Tablica scope przypisuje publikacje w kolejności pliku do numerów rozdziałów. Po zmianach uruchom także python3 learning/report.py w celu odświeżenia spisu COURSES.md. Generator audytu zakłada dotychczasową kolejność 89 wpisów. Przed zmianą ich układu zaktualizuj grupy w learning/audit.py.
