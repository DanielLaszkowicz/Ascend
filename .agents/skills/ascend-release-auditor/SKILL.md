---
name: ascend-release-auditor
description: Użyj przed zamknięciem większej zmiany lub wydania Ascend, przy ocenie gotowości, kontroli regresji i prośbie o potwierdzenie, czy udany build wystarcza do zakończenia prac.
---

# Audyt wydania Ascend

1. Ustal bazę porównania, zakres zlecenia i aktualny stan Git. Przejrzyj różnice zatwierdzone, robocze, przygotowane oraz nowe pliki. Szukaj regresji danych, funkcji offline, widżetów, identyfikatorów i dostępności. Nie przywracaj cudzych zmian. Zgłaszaj problemy z lokalizacją, skutkiem i sposobem odtworzenia.
2. Otwórz [procedurę prób](references/proby.md). Potwierdź lokalne ścieżki i treść skryptów, następnie uruchom learning, planner, art i przy Atlasie także atlas. Zapisz wyniki osobno. Przy błędzie ustal przyczynę, kontynuuj niezależne próby.
3. Potwierdź projekt, schemat Ascend i symulator iPhone 16 Pro Max. Zbuduj aplikację i uruchom adekwatne testy UI na izolowanych danych. Sprawdź liczbę wykonanych i pominiętych przypadków w xcresult.
4. Przejdź Atlas → kurs → praktyka → plan dnia. Sprawdź ukończenie, cofnięcie, ponowne otwarcie, zmianę daty i zachowanie postępu po aktualizacji treści. Zweryfikuj uruchomienie offline. Uzupełnij luki automatyzacji próbą ręczną. Użyj kryteriów dostępności z `$ascend-design-guardian`, przy mapie pomiarów z `$ascend-atlas-engineer`, przy treściach migracji z `$alexandria-course-editor`.
5. Powtórz dotknięte próby po poprawkach. W raporcie podaj wersję, urządzenie, dokładne wykonane polecenia, wyniki, ograniczenia i ścieżki dowodów. Oddziel testy historyczne od bieżących.

## Decyzja

Każdą pozycję oznacz jako zaliczoną, niezaliczoną, niewykonaną lub nieadekwatną z powodem. Gdy brakuje istotnego dowodu, wskaż otwartą próbę i wstrzymaj rekomendację. Sam build nie potwierdza gotowości. Audyt nie upoważnia do wysyłki, publikacji ani instalacji na urządzeniu właściciela.
