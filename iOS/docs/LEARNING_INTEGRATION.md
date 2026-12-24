# Nauka i plan dnia

Przycisk w PracticePanel otwiera TaskEditor z tytułem, instrukcją, kategorią, czasem i domyślną datą. Po zatwierdzeniu DayBook zawiera najwyżej jeden wpis pod kluczem practice-<ID>. Przycisk zmienia się w potwierdzenie z datą. Ponowne otwarcie edytuje ten sam wpis.

Journal.records przechowuje stan praktyki oraz opcjonalną datę jej wykonania. Journal.row oblicza status wyświetlany w planerze. Nie sumuj obu widoków tego samego ćwiczenia jako dwóch aktywności. Ukończenie kursu, lektura, wynik quizu i praktyka są osobnymi zdarzeniami. XP i warunki odblokowania programu pozostają w ProgressData.

Pierwsze uruchomienie przejmuje wpisy z poprzednim znacznikiem assigned. Bez zapisanej daty zaplanowania ćwiczenie trafia do dnia migracji. Stary stan zaliczenia jest zachowany. Brak daty historycznego wykonania nie zwiększa licznika praktyki w podsumowaniu. Powtórzenie migracji jest bezpieczne.

CourseTile i CourseReader są wspólne dla Dzisiaj i Odkrywaj. Po przeczytaniu materiału odsyłają do praktyki, quizu lub podsumowania. Na dziś korzysta z istniejących artykułów i zapisanych zakładek. Nie ma połączenia z serwisem wiadomości.

## Wersja 2.1.1

Zapisany punkt przewijania jest niezależny od najdalszej przeczytanej pozycji. Stan lektury, praktyki, quizu i ukończenia kursu opisuje [checkpoint](ASCEND_2_1_1_CHECKPOINT.md). Używaj Record.readingProgress do prezentowania postępu oraz Record.lastReadingPosition do przywracania miejsca w tekście. Użycie samego location.progress w pasku postępu ponownie wprowadziłoby błąd z wersji 2.1.

## Do kolejnego audytu redakcyjnego

- „Pierwszy tydzień” i „Bilans miesiąca” warto doprecyzować o kontekst treningu.
- „Ruch pod kontrolą” można uściślić o kryterium oceny powtórzeń.
- W „Jak suszyć włosy?” i „Garderoba do pracy” warto sprawdzić, czy każdy z ośmiu rozdziałów wymaga osobnego przykładu. Sama długość nie przesądza o skróceniu.

W wydaniu 2.1 nie zmieniono treści źródłowych kursów.
