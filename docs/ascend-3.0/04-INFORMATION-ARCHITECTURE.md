# Mapa produktu 3.x

```mermaid
flowchart LR
  Sources[Alexandria • redakcja] -->|zatwierdzony pakiet| Academy[Kursy i lekcje]
  Discover[Odkrywaj] --> Academy
  Atlas[Atlas • SkillGraph] -->|ID kursu| Academy
  Atlas -->|ID tematu| Missions[Misje • ProgressData]
  Academy -->|próby i pozycja| Journal[Dziennik]
  Health[Zdrowie] -->|recenzja i ryzyka| Library[Biblioteka]
  Discover --> Library
  Profile[Profil] -->|cele i czas| Rank[Ranking lokalny]
  Journal --> Rank
  Rank --> Discover
  Rank -->|sugestia| Today[Dzisiaj]
  Journal --> Today
  Missions --> Today
  Today -->|potwierdzona praktyka| Journal
  Journal -->|postęp| Atlas
  Missions --> Widget[Widżet]
  Today -. projekcja przyszła .-> Widget
  Widget -->|trasa| Today
  Products[Produkty] -->|opcjonalna lista| Today
  Community[Społeczność • odłożona]
```

## Inwentarz zakresu
I = istnieje podstawa, U = istnieje częściowo lub wymaga poprawy, D = do zaprojektowania, P = planowane, X = eksperyment, F = odłożone. Klasyfikacja docelowego zakresu opiera się na przeglądzie modułów. D i P nie przesądzają o braku pojedynczych pól w kodzie. Dowody i ograniczenia w [audycie](02-CURRENT-STATE-AUDIT.md), [danych](26-DATA-ARCHITECTURE.md) i [ekosystemie](22-APPLE-ECOSYSTEM.md).

## A. TODAY — system codziennego działania

- **I** Plan dnia
- **I** Cele
- **I** Priorytety
- **I** Zadania
- **I** Rutyny
- **I** Misje
- **D** Nawyki
- **U** Kalendarz
- **I** Refleksje
- **U** Podsumowania
- **D** Planowanie tygodnia
- **I** Adaptacja do dostępnego czasu
- **I** Adaptacja do grafiku pracy
- **I** Zadania na 5, 15, 30 i 60 minut
- **U** Tryb minimalnego dnia
- **U** Kontynuowanie rozpoczętych działań

## B. DISCOVER — odkrywanie wiedzy

- **I** Personalizowany feed
- **I** Kategorie
- **I** Ścieżki edukacyjne
- **I** Kursy
- **I** Artykuły
- **I** Krótkie lekcje
- **D** Studia przypadków
- **U** Rekomendacje
- **I** Wyszukiwanie
- **P** Kolekcje
- **U** Biblioteka
- **U** Historia
- **I** Materiały zapisane na później

## C. ACADEMY — system edukacji

- **I** Kursy
- **I** Rozdziały
- **I** Lekcje
- **I** Przykłady
- **U** Quizy
- **U** Ćwiczenia decyzyjne
- **I** Praktyka
- **U** Powtórki
- **D** Active recall
- **X** Spaced repetition
- **P** Notatki
- **U** Zakładki
- **U** Podsumowania
- **U** Pomiar zrozumienia i zastosowania wiedzy

## D. ATLAS — mapa rozwoju

- **I** Dziedziny
- **I** Gałęzie
- **I** Kompetencje
- **I** Poziomy szczegółowości
- **I** Zależności
- **I** Powiązania tematyczne
- **I** Odblokowania
- **U** Progres
- **D** Rekomendowane ścieżki
- **P** Cele długoterminowe
- **I** Węzły aktywne
- **U** Kolejne kroki
- **I** Praktyki
- **U** Wizualizacja rzeczywistych postępów

## E. ALEXANDRIA — infrastruktura wiedzy

- **U** Bazy źródłowe
- **D** Dossier tematyczne
- **P** Źródła naukowe
- **P** Książki
- **P** Materiały branżowe
- **X** Fora
- **X** Reddit
- **X** Opinie użytkowników
- **D** Twierdzenia
- **D** Poziom wiarygodności
- **D** Sprzeczne informacje
- **D** Recenzje eksperckie
- **I** Wersjonowanie
- **U** Data aktualizacji
- **U** Redakcja kursów
- **U** Kontrola jakości
- **U** Publikacja
- **U** Migracja postępów

## F. PROFILE — osobisty system progresu

- **U** Profil
- **I** Preferencje
- **I** Cele
- **I** Zainteresowania
- **I** Priorytety
- **U** Statystyki
- **U** Historia
- **D** Dziennik
- **I** Poziomy
- **D** Osiągnięcia
- **X** Streaki
- **D** Dokumentacja zmian
- **U** Personalizacja rekomendacji
- **D** Prywatność
- **U** Eksport danych

## G. HEALTH — zdrowie

- **P** Sen
- **P** Regeneracja
- **U** Badania laboratoryjne
- **U** Suplementacja
- **U** Farmakoterapia
- **D** Konsultacje
- **F** Historia wyników
- **D** Przypomnienia
- **U** Informacje o skuteczności
- **U** Koszty w Polsce
- **U** Przeciwwskazania
- **U** Interakcje
- **D** Poziom dowodów naukowych

## H. ECOSYSTEM

- **I** WidgetKit
- **U** Widgety ekranu głównego
- **U** Widgety ekranu blokady
- **X** Live Activities
- **X** Dynamic Island
- **I** Powiadomienia
- **U** App Intents
- **P** Shortcuts
- **U** Deep Links
- **F** Apple Health
- **P** Apple Calendar
- **F** Telegram
- **F** Synchronizacja urządzeń
- **U** Backup
- **I** Praca offline

## I. FUTURE COMMUNITY

- **F** Profile społecznościowe
- **F** Grupy
- **F** Mentorzy
- **F** Wspólne wyzwania
- **F** Dyskusje
- **F** Udostępniane ścieżki rozwoju
- **F** Treści społecznościowe
- **F** Moderacja
- **F** Weryfikacja informacji
- **F** Bezpieczeństwo młodszych użytkowników

## J. PRODUKTY — katalog i listy

- **D** Karta produktu lub usługi
- **D** Obserwacje cen w PLN
- **D** Lista życzeń
- **D** Lista zakupów
- **D** Posiadane
- **P** Porównanie
- **P** Budżet i priorytety
- **P** Przypomnienia o zapasie

## Zależności i odpowiedzialność

- Dzisiaj odczytuje plan, misje i bieżący czas. Zapis należy do właściciela rekordu. Każda sugestia ma osobne zatwierdzenie. Widget dostaje ograniczony wycinek, bez notatek.
- Odkrywaj składa indeks z postępem. Czytnik otwiera tę samą wersję z karty, wyszukiwarki i Atlasu. Stan karty pozostaje odtwarzalny po zamknięciu.
- Profil kontroluje cele, bibliotekę i prywatność. Metryki pochodzą z wystąpień zadań i prób. Cena, poradnik i konkretna czynność mają osobne identyfikatory.
- Alexandria publikuje pakiety po recenzji. Zmiana tytułu nie może unieważnić zapisów. Warunkiem nowych domen Atlasu jest skalowalna geometria i test starych ID.
- Produkty (D) łączą dostępność w Polsce, obserwacje cen, budżet i listy z lekcją przez ID. Praktyka musi być dostępna bez zakupu.
- Społeczność (F) wymaga osobnego modelu zgody i lokalnie prywatnego profilu domyślnego. Przed prototypem z prawdziwymi użytkownikami zaprojektować zgłaszanie, blokadę, moderację źródeł i procedurę odwołań. Brak prywatnych kontaktów dorosły–małoletni i automatycznego udostępniania zdjęć, zdrowia i dziennika. Odroczyć backend.

[Plansza do filtrowania](index.html#map) i [podgląd wszystkich statusów](architecture.png). Moduły pełnią różne role. Dziesięć grup funkcji nie oznacza dziesięciu głównych zakładek.
