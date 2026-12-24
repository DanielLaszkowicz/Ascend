# Ascend 2.1

Wszystkie przyszłe ekrany korzystają ze wspólnego systemu w App/Design.swift. Najpierw sprawdź, czy rolę elementu obsługuje istniejący komponent. Zmiany wspólne wprowadzaj w definicji komponentu.

## Fundamenty

- DS.background jest czarne. DS.surface #101012 służy zwykłym kartom, DS.secondary #151518 wyróżnieniom, a DS.raised #1B1B1F elementom na wierzchu.
- Tekst korzysta z #F5F5F7, #B8B8C0 i #96969F. Główny przycisk ma #F59D43. DS.ink dobiera akcent do podpisu kategorii. Znaczenie stanu wyraża także etykieta lub symbol.
- Stosuj SF Pro i style Dynamic Type. Nagłówek ekranu używa largeTitle, priorytet title, sekcja title2, wiersz body, metadane caption. Unikaj obcinania tytułów.
- Margines 18 pt, wypełnienie 20 pt, odstęp między kartami 16 pt, sekcjami 24 pt. Promienie 22 i 24 pt. DS.motion trwa 0,2 s. Redukcja ruchu wyłącza animację układu.

## Komponenty

PageHeader, CategoryBar i Monogram obsługują nawigację. editorialSurface i ascendPanel rysują powierzchnie. Plate używa ilustracji kursu i próbuje EditorialStore przy braku wariantu. Nie kadruj obiektu. Gdy ilustracji brakuje, tekst może wykorzystać całe miejsce.

DailyFocusCard ma jeden główny przycisk oraz menu. CourseTile odpowiada też za kontynuację. PlannerRow rozdziela zaznaczenie i edycję, a WeekStrip obsługuje nawigację po lokalnych dniach. Stosuj SF Symbols dla czynności i zachowuj obszar dotyku około 44 pt. Sprawdź mały ekran, czytnik ekranu i powiększony tekst przed wydaniem.
