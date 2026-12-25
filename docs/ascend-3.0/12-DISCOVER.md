# Odkrywaj • kontynuacja i wybór

[Stan obecny](../../iOS/docs/DISCOVER_DESIGN_SYSTEM.md) daje dobry punkt wyjścia. Po nagłówku proponuję wyszukiwanie i poziome kategorie, pojedynczy wiersz „Kontynuuj” z numerem rozdziału, potem szerokie bloki z konkretnym rezultatem. Wybrana kategoria przywraca kolejność ścieżki. Wyszukiwanie zawęża bieżący filtr, a wynik zerowy daje „Pokaż wszystkie kategorie”. Osobno brak pliku katalogu z ponowieniem. Po powrocie przywróć ID i offset, także po zapisaniu lekcji.

|Element|Specyfikacja do wdrożenia|
|---|---|
|Standard|440 − 2 × 17 = 406 pt. Po paddingu 19, grafice 149 i przerwie 12 zostaje 207 na tekst. Tytuł rośnie w pionie. Minimum 221 wysokości.|
|Wyróżnienie|Min. 266 pt, grafika 178. Przy wąskim polu tekstu przenieś ją pod opis, jak w porównaniu C. Bez obcinania przedmiotu.|
|Tekst|Kariera · 5 min, „Słuchanie w praktyce”, jeden rezultat. Jeśli czas nieznany pomiń liczbę. Czas rozdziału odróżnij od całego kursu.|
|Sterowanie|Zakładka 44 × 44 poza akcją otwarcia. Odczyt „Usuń z zapisanych”. Filtr „W toku”, „Zapisane”, „Do 15 min” z liczbą wyników.|
|Rekomendacja|„Bo ćwiczysz słuchanie” otwiera uzasadnienie i ukrycie. Zachować ręczne odświeżanie. Brak podwójnego wystąpienia karty kontynuacji.|
|Obraz|Plate, potem EditorialStore, potem szeroki tekst. Sprawdzić najdłuższy polski tytuł, AX i brak ryciny.|

Warianty w [pracowni](studio.html) porównują hierarchię i proporcje. Filtry, wyszukiwanie, zakładki oraz przewijanie długiego katalogu pozostają do próby w aplikacji.
