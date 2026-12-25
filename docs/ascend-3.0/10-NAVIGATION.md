# Nawigacja • umowa tras

[Root](../../iOS/App/Ascend.swift#L59) ma pięć stosów. Pozostaw tagi 0 Dzisiaj, 3 Odkrywaj, 1 Atlas (obecnie Ascend), 4 Zdrowie, 2 Profil. Bez nowej zakładki dla kursu, listy zakupów czy redakcji. Kalendarz przy dacie, biblioteka w Profilu ze skrótem z Odkrywaj. Cofnięcie na początek po ponownym stuknięciu aktywnej karty dopiero po ochronie szkicu.

|Wejście|Rozwiązanie docelowe|Powrót i błąd|
|---|---|---|
|ascend://topic/ID|Zachować rozpoznanie istniejącego numeru, aktywować 1|Wróć do zapamiętanej kamery. Nieznany temat → komunikat i Dzisiaj|
|ascend://today|0 i dzisiejsza data, także po przeglądaniu jutra|Brak danych → ponów odczyt, rozróżnij pusty dzień|
|Propozycja course/ID|Kurs w stosie nadawcy, z zewnątrz w 3|Zachować zapytanie, filtr, przewinięcie i ID bloku. Wycofany kurs → biblioteka|
|Propozycja practice/ID|0 i szczegóły konkretnego wystąpienia|Po zmianie daty otworzyć nowy termin. Nie tworzyć drugiej kopii|
|Mapa → kurs → plan|Zapisać kontekst mapy przed prezentacją. Dodanie potwierdza termin w miejscu|Opcja „Pokaż w planie” przełącza kartę, „Wróć na mapę” odtwarza filtr i węzeł|

Tylko jeden arkusz edycji naraz. Gest w dół na zmienionym formularzu wywołuje wybór zachowania szkicu lub odrzucenia. Gdy przychodzi link w trakcie edycji, zachować oczekujący cel do zamknięcia arkusza. Zewnętrzny adres nie zapisuje postępu. Testować złą domenę, obcy typ, pusty ID, nieaktualny link po migracji, start zimny i powtórzenie przy otwartym celu.

## Regresja wymagająca odtworzenia w 3.1

P1. W dwóch przejściach Warstwy → Wszystkie tematy → Kadry bazowe widać nadal drzewo. Po dotknięciu w osobnej próbie aplikacja zarejestrowała ostrzeżenie o ponownej deklaracji celu dla Swift.Int. Plik probe-warning.txt w prywatnym katalogu audytu. [Główna karta](../../iOS/App/Ascend.swift#L63) oraz [World w Warstwach](../../iOS/App/SkillDetail.swift#L91) deklarują ten sam typ. [Arkusz](../../iOS/App/SkillAtlas.swift#L193) ma własny stos i reaguje na zmianę głównej ścieżki. Zbieżność wskazuje kierunek diagnozy. Nie przeprowadzono testu po poprawce.

Przy następnym wdrożeniu porównaj stos arkusza i stos główny przed stuknięciem i po nim, z aktywnym i nieaktywnym celem. Rozważ jednoznaczny typ trasy tematu w arkuszu, z jednym miejscem obsługi. Zachowaj numeryczny ID w danych i stary URL. Zweryfikuj tytuł „Tydzień 1”, akcję śledzenia, jej odwrócenie, powrót do drzewa i do Warstw, kadr Atlasu i brak ostrzeżenia. Sprawdź również wyszukiwanie i link „Następny krok” używające tego samego typu. Zmiana czasu oczekiwania testu nie naprawia nieprawidłowego stosu.
