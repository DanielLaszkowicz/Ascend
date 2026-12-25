# Kontrola ekranu na iPhonie 16 Pro Max

Najpierw odczytaj aktualne wartości z `AscendDesign` w `iOS/App/Design.swift`. W wersji 2.2.1 DS.inset / padding to 18 / 20 pkt, gap / sectionGap to 16 / 24, radius / hero to 22 / 24. Korzystaj z tokenów. Porównaj PageHeader i CategoryBar w Ascend.swift oraz Plate i CourseTile w Courses.swift. Sprawdź kontur editorialSurface, hierarchię title / section / row / meta, kadrowanie grafiki i kontrast szczegółów.

| Stan | Co sprawdzić w uruchomionej aplikacji |
| --- | --- |
| Podstawowy | Pierwszy widok, marginesy, bezpieczne obszary, symbol, wyrównanie i główna akcja |
| Pusty | Pusty filtr lub brak postępu, zrozumiała wskazówka i działające wyjście |
| Długi | Wielowierszowy polski tytuł, duży tekst dostępności, przewijanie bez obcięcia akcji |
| Rozpoczęty | Wznów kurs, wróć, sprawdź pozycję i oznaczenie postępu |
| Ukończony | Otwórz ponownie, sprawdź oznaczenie i brak drugiego zaliczenia |

Użyj danych testowych. Przejrzyj testEditorial, testCategories i testReadStatus w `iOS/UITests/AscendFlow.swift`, dobierz pasujące testy zgodnie z [procedurą symulatora](../../ascend-release-auditor/references/proby.md). Uzupełnij brakujące przypadki ręcznie. Sprawdź dotyk DS.hit (44 pkt w 2.2.1), niezależność zakładki od akcji całej karty, aktywację VoiceOver i obsługę bez animacji przestrzennej. Jeśli VoiceOver nie jest dostępny, zapisz osobno wynik inspekcji etykiet i brak odsłuchu.

Zapisuj lokalnie poza repo. Dla każdej próby podaj stan, oczekiwany i faktyczny wynik, odnośnik do obrazu lub załącznika XCTest. Usuń dane identyfikujące z udostępnianych dowodów.
