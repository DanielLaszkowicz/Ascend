# Zdrowie · edukacja i przygotowanie do wizyty

W [health.json](../../iOS/App/health.json) są 9 pozycji badań, 3 suplementów i 4 leków. [HealthHub](../../iOS/App/Health.swift#L16) pozwala szukać we wszystkich grupach, przejrzeć korzyści i ograniczenia, otworzyć źródła i zapisać pytanie do omówienia. Zachować listę na wizytę. Audyt obejmuje strukturę. Nie oceniano wskazań, cen ani aktualności medycznej.

|Dowód w [Health.swift](../../iOS/App/Health.swift)|Ryzyko|Decyzja przed rozbudową|
|---|---|---|
|P1, wiersze 7, 23–28 i 98. Tytuł pełni rolę ID w healthQuestions.|Po zmianie nazwy pytanie może zniknąć z listy.|Wprowadzić mapę dawnych tytułów na trwałe ID. Zachować nierozpoznane wpisy i poprzedni zapis.|
|P1 dla nowych publikacji, wiersze 3–6 i 101. Jedna stała data dla źródeł i cen, brak struktury recenzji.|Czytelnik nie ustali, które twierdzenie i cenę sprawdzono.|Osobne daty oceny treści i obserwacji rynku. Zablokować wydanie ryzykownej treści bez zgody eksperta.|
|P2, wiersze 9–13. Brak lub błąd JSON zwraca pustą listę, indeks ikony zakłada grupę 0–2.|Awarię można pomylić z pustymi wynikami, obca grupa grozi błędem indeksu.|Walidacja przed pakowaniem, stan błędu katalogu, bezpieczna ikona domyślna.|
|P2, wiersze 89–97. Cena nad ograniczeniami.|Porównanie handlowe może zdominować ocenę ryzyka.|Przenieść koszt pod bezpieczeństwo i pytania.|

## Proponowany szczegół

1. Obszar → pytanie edukacyjne → zakres i data aktualizacji. Wyświetlić źródło publicznego zalecenia, jego adresatów i wersję tylko po recenzji.
2. „Co wiadomo?” z oceną konkretnego twierdzenia, uzasadnieniem, ograniczeniami i datą. Stany „Sprawdzono”, „Sprzeczne dane”, „Brak oceny”, „Wymaga aktualizacji”. Brak oceny nie oznacza braku ryzyka.
3. Ryzyko, przeciwwskazania, interakcje i alternatywy w osobnych wierszach. Nieobecność informacji oznaczyć „Nie zweryfikowano”. Wstrzymać część instruktażową bez zatwierdzenia, także offline.
4. Najważniejsza czynność „Zapisz pytanie na wizytę”. Przykład demonstracyjny „Jakie informacje zabrać na konsultację?”. Po zapisie „Pokaż pytania”, następnie powrót do tej samej karty. Osobna zakładka materiału ma zachować wersję i oznaczać aktualizację po powrocie.
5. Dostępność w Polsce, jednostka, miejsce, koszt w PLN, data sprawdzenia i źródło ceny. Gdy brak wiarygodnej obserwacji, „Cena niezweryfikowana”. Osobno bibliografia, zakres recenzji i data kolejnego przeglądu. Offline pokazać opis źródła przed linkiem.

Docelowe filtry obejmują profilaktykę, sen, regenerację, badania, suplementację, farmakoterapię i konsultacje. Historię wyników oraz neutralne przypomnienia odłożyć do projektu prywatnego magazynu z odrębną zgodą. Bez nazw substancji na ekranie blokady. Wyłączyć rekomendacje zakupowe na podstawie zdrowia, diagnozowanie, dobór leczenia, nagrody i odblokowania za leki lub zabiegi.

Próby wymagane przed wdrożeniem obejmują stary tytuł, dwuznaczny alias, brak sieci, wygasłą recenzję, niezależne daty źródła i ceny, błędny pakiet oraz odczyt VoiceOver ryzyka przed kosztem. Odpowiedzialność ekspercką opisuje [Alexandria](16-ALEXANDRIA.md).
