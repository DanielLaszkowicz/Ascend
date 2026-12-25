# Dobór następnego działania

[Obecny ranking](../../iOS/docs/RECOMMENDATION_ENGINE.md) już łączy cel (+30), ścieżkę (+25), zainteresowanie (+20), zapis lub otwarcie (+10), poziom i czas (+10), ocenę × 20 i eksplorację 0–5. [DayState](../../iOS/docs/PERSONALIZATION_ENGINE.md) chroni wybór ręczny. Zachować oba mechanizmy i dołączyć ślad decyzji.

1. Pierwsze otwarcie pyta o jeden cel, kontekst i czas 5/15/30/60. Pozwól pominąć wszystkie pytania. Grafik, koszty, poziom i format dobrowolnie później. Nie zastępuj starego profilu.
2. Przed rankingiem odfiltruj nieaktualne materiały, nieuprawnione rekomendacje medyczne, ukryte sugestie i wymagane zakupy ponad budżet. Nieznana cena przy limicie → tylko wariant bez zakupu. Wykluczenia nie usuwają wyników ręcznego wyszukiwania bezpiecznych materiałów.
3. Dzisiaj pokazuje ręczny krok, później pasujące do okna rozpoczęte czynności. Rano proponuj lekturę, wieczorem refleksję według godzin użytkownika. Przy braku dopasowania nie skracaj samowolnie ćwiczenia. Odkrywaj używa wag kursów i dywersyfikacji. Rozstrzygaj remisy po ID przy stałym ziarnie sesji. Zapisuj powody w pamięci, bez treści notatek.
4. Przykład bez bonusu pierwszego wejścia i eksploracji. Kurs A ma cel i zgodność czasu (40), B aktywną ścieżkę i zainteresowanie (45). Wygrywa B. „Wznawiasz ścieżkę, którą wybrałeś” + „Zmień”, „Nie teraz”, „Ukryj”. Gdy B trwa 30 min, w oknie 5 min pokaż A, jeśli mieści się w czasie.
5. Po tygodniu pokaż planowane i wykonane próby oraz jedno pytanie o użyteczność. Po miesiącu porównaj liczbę prób w różnych sytuacjach, uzgodnij nowy cel. Po przerwie zaproponuj minimalny dzień, nigdy automatyczne nadrabianie.

Testy obejmują puste dane, ukrycie i odwrócenie oceny, zmianę czasu, brak sieci, konflikt z ręcznym wyborem, stałość kolejności i dwóch identycznych kandydatów. Opcjonalny mentor 4.0 może objaśniać zwrócone ID. Bez uprawnień zapisu, danych zdrowotnych, zewnętrznego transferu domyślnego ani wydatków bez limitu i zgody. Timeout i brak sieci pozostawiają lokalny wynik.
