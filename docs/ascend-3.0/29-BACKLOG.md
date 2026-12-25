# Backlog · kolejność wykonania

Pierwsze 20 pozycji prowadzi od ochrony istniejących danych do sprawdzalnej pętli nauka → działanie. Dalsze pozycje są większymi pakietami do podziału po walidacji. [CSV](backlog.csv) zachowuje kolejność i zależności. Wersja wskazuje najwcześniejszą planowaną dostawę, kolejność ID rozstrzyga priorytet w dostawie. Must Have warunkuje wskazany etap, Should Have można wydzielić do poprawki, Could Have zależy od wyników prób, Future pozostaje poza zobowiązaniem.

|ID|Wersja|Grupa|Zależy od|Praca|Warunek odbioru|
|---|---|---|---|---|---|
|01|3.0|Must Have|–|Wybrać kierunek po porównaniu 15 ekranów i potwierdzić nazwy zakładek|Decyzja właściciela oraz wskazane odstępstwa w rejestrze|
|02|3.0|Must Have|–|Odtworzyć prywatny plik Figma z lokalnych projektów i sprawdzić dostęp|Właściciel otwiera plik, edytuje wariant, przechodzi i cofa 8 ścieżek|
|03|3.1|Must Have|–|Zamrozić syntetyczne zapisy v2.2.1 i oczekiwane wyniki|Pusty, rozpoczęty, ukończony i uszkodzony zapis mają jawne asercje|
|04|3.1|Must Have|03|Rozdzielić błąd odczytu, kodowania i pusty dziennik|Uszkodzone bajty bez zmian, brak fałszywego potwierdzenia po restarcie|
|05|3.1|Must Have|03|Ustalić identyfikację misji, zadania i ćwiczenia we wspólnym zestawieniu|Przeniesiona praktyka jest liczona raz, stary wpis bez skillID działa|
|06|3.1|Must Have|04 05|Dodać rozpoznawanie tras dnia, tematu, kursu i praktyki|Start zimny i ciepły trafia do celu, nieznane ID daje bezpieczny powrót. Odtworzyć testFreshSimulator:50 i potwierdzić dojście do śledzenia z drzewa i linku|
|07|3.1|Must Have|01 06|Zachować pięć zakładek i zmienić widoczną nazwę Ascend na Atlas|Dotychczasowe adresy i klucze działają, wybór i stos wracają po przełączeniu|
|08|3.1|Must Have|06|Uzgodnić tekst widżetu misji z rzeczywistym celem linku|Przy samej rutynie widżet nie ogłasza wykonania dnia, brak celu otwiera Dzisiaj|
|09|3.1|Must Have|05 07|Pokazać priorytet, czas, powód i jedną akcję na Dzisiaj|Pusty dzień pozwala dodać zadanie, pełny wskazuje jeden krok i zakres licznika|
|10|3.1|Must Have|09|Wprowadzić pomijalny wybór celu, zainteresowań i czasu|Pominięcie daje plan domyślny, istniejący profil zachowuje ustawienia|
|11|3.1|Must Have|09|Udostępnić zmianę tygodnia i edycję daty bez szukania w menu|Tydzień bez menu, anulowanie bez zmian, dwa wystąpienia mają odrębne ID i widoczną oraz odczytywaną datę źródłową po przełożeniu|
|12|3.1|Must Have|11|Sprawdzić wykonanie, cofnięcie, ponowienie i północ|Po restarcie stan właściwego dnia zgadza się z licznikiem bez duplikatów|
|13|3.1|Should Have|09|Dodać jawny zakres trybu minimum i powrót po przerwie|Ukryte pozycje zachowane, można przywrócić cały dzień|
|14|3.1|Must Have|08 10 12|Zamknąć regresję pierwszego dnia i wejścia z widżetu|Próby offline na 16 Pro Max, VoiceOver, duży tekst i ograniczenie ruchu z dowodami|
|15|3.2|Must Have|14|Uzgodnić wyszukiwanie i powrót z materiału w Odkrywaj|Zachowany filtr i pozycja po otwarciu, brak wyniku daje reset|
|16|3.2|Must Have|15|Rozdzielić lekturę, quiz i praktykę na stronie kursu|Kurs ukończony bez próby nie pokazuje zdanego quizu|
|17|3.2|Must Have|16|Zabezpieczyć powrót do akapitu i czytelny błąd otwarcia|Zmiana tekstu systemowego i restart zachowują akapit, brak pliku nie kasuje historii|
|18|3.2|Should Have|17|Dodać tryb skupienia i wyjście do spisu|Po 30 minutach dostępne wyjście i powrót do akapitu także z VoiceOver|
|19|3.2|Must Have|16 17|Po próbie pokazać uzasadnienie i skrót do ćwiczenia w planie|Drugi wybór otwiera istniejące practice-sales3 bez tworzenia kopii|
|20|3.2|Must Have|19|Przejść od Atlasu przez sales3 i zadanie do tego samego kadru|Po restarcie jedna praktyka, zachowane próby, filtr i cel kamery|
|21|3.3|Must Have|20|Sprawdzić granice kamery, odblokowania i alternatywną listę|Wszystkie obecne ID osiągalne, filtr odwracalny, brak skoku przy puszczeniu|
|22|3.4|Must Have|03 20|Przygotować dossier sales3, mapę twierdzeń i próbę A → B → A|Brak osieroconych fragmentów, wyniki wracają do właściwej wersji|
|23|3.5|Should Have|14 20|Włączyć wyjaśnialny dobór do czasu i grafiku|Użytkownik może odrzucić propozycję i cofnąć preferencję|
|24|3.6|Should Have|22|Powiązać rutynę wyglądu z listą produktów i budżetem|Cena bez daty nie jest bieżąca, plan działa bez zakupu|
|25|3.7|Must Have|22|Zabezpieczyć pytania po zmianie tytułu i wprowadzić wymóg recenzji|Stare pytania odnalezione, brak recenzji zatrzymuje ryzykowne wydanie|
|26|3.8|Should Have|22|Rozszerzyć ćwiczenia rozmowy o nowy kontekst i powtórki|Transfer oceniony na nowym przykładzie z możliwością pominięcia|
|27|3.9|Should Have|08 14 19|Zweryfikować uprawnienia, projekcję i odświeżanie widżetów|Brak dostępu skutkuje uczciwym skrótem, dostęp daje poprawny odczyt po zmianie dnia|
|28|3.9|Could Have|27|Sprawdzić skrót do sesji z App Intents|Brak danych prywatnych w opisie, użytkownik może przerwać|
|29|4.0|Future|23 25 26|Zweryfikować potrzebę mentora na fikcyjnych danych|Odrzucenie sugestii i wskazanie pochodzenia bez wysyłania dziennika|
|30|4.0+|Future|29|Ocenić gotowość do społeczności i moderacji|Oddzielna decyzja po ocenie bezpieczeństwa młodszych osób, bez uruchamiania backendu|

## Zależności

```mermaid
flowchart LR
 A03[03] --> A04[04] & A05[05]
 A04 & A05 --> A06[06]
 A01[01] & A06 --> A07[07]
 A06 --> A08[08]
 A05 & A07 --> A09[09]
 A09 --> A10[10] & A11[11] & A13[13]
 A11 --> A12[12]
 A08 & A10 & A12 --> A14[14]
 A14 --> A15[15] --> A16[16] --> A17[17]
 A17 --> A18[18]
 A16 & A17 --> A19[19] --> A20[20]
 A20 --> A21[21]
 A03 & A20 --> A22[22]
 A14 & A20 --> A23[23]
 A22 --> A24[24] & A25[25] & A26[26]
 A08 & A14 & A19 --> A27[27] --> A28[28]
 A23 & A25 & A26 --> A29[29] --> A30[30]
 A02[02 · odbiór Figmy]
```

Ścieżka krytyczna funkcjonalna biegnie przez 03 → 04 i 05 → 06 → 07 → 09 → 11 → 12 → 14 → 15 → 16 → 17 → 19 → 20 → 22. Przed 07 potrzebny wybór 01, przed 14 także 08 i 10. Czas równoległych gałęzi pozostaje do estymacji. 02 warunkuje odbiór projektu w Figmie, nie blokuje lokalnego zabezpieczania danych. 25 obowiązuje **przed pierwszą zmianą tytułów lub publikacją nowych treści zdrowotnych**, nawet jeśli zostaną przyspieszone.
