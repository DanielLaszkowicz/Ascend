# Dzisiaj

Root udostępnia Player i Academy. Player używa istniejącego zapisu ProgressData, wspólnego z widżetami. Academy przechowuje dziennik nauki. Nowe opcjonalne pole Journal.planning zawiera DayBook. Brak pola w starszej wersji oznacza pusty planer. Brak daty wykonania starego ćwiczenia pozostaje brakiem daty.

App/Planner.swift zawiera lokalne daty, reguły i modele. Dniem jest klucz kalendarza gregoriańskiego w aktualnej strefie urządzenia. Dodawanie dni używa Calendar, bez założenia 24 godzin. Poniedziałek ma indeks 0. Zmiana daty aktualizuje bieżący ekran, a oglądany inny dzień pozostaje wybrany. Początek dnia roboczego zmienia kontekst sekcji, granicą daty pozostaje północ.

App/Today.swift składa widok z DaySnapshot. Zmiana daty, wejście do aplikacji i świadome zmiany danych odświeżają migawkę. W trakcie przewijania nie ma zegara zmieniającego kolejność sekcji. Widok tygodnia odczytuje siedem dni. Planer nie potrzebuje internetu. App/DayExtras.swift zawiera ustawienia, dobór aktywności, przegląd zaległości i refleksję. App/DayEditor.swift odpowiada za formularz i lokalne powiadomienia.

Dane należą do jednego profilu na urządzeniu. UserDefaults nie jest szyfrowanym dziennikiem medycznym. Nie ma synchronizacji z WWW ani wysyłania treści refleksji. Przed rozwojem historii na wiele lat lub dodaniem kont warto wydzielić osobny magazyn i migrację wersji.
