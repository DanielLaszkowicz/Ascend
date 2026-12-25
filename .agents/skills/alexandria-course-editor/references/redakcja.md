# Arkusz redakcji i bezpiecznej zmiany

## Zbieranie materiałów

| Warstwa | Minimalny zapis |
| --- | --- |
| Dossier | Pytanie, odbiorca, kontekst decyzji, granice i braki |
| Źródło | Autor, tytuł, rok jeśli znany, URL, dokładne miejsce, rodzaj i faktyczna data weryfikacji |
| Twierdzenie | Treść własnymi słowami, typ, powiązane źródło, ograniczenie, ewentualne sprzeczności i status recenzji |
| Lekcja | Cel, sytuacja, możliwe wybory, konsekwencje, przeciwwskazania, miernik i odnośniki do twierdzeń |
| Postęp | Osobny syntetyczny zapis do próby odtworzenia. Nie kopiuj dziennika użytkownika do dossier |

Dowód opisuj w granicach metody i badanej grupy. Hipotezę oznacz jako przypuszczenie. Praktyce branżowej przypisz kontekst użycia. Wpis z forum dokumentuje doświadczenie autora. Gdy nie ma podstawy do generalizacji, zawęź lub wycofaj tezę. Oddziel status „sprawdzono adres” od „zweryfikowano twierdzenie”. Nie importuj całych wpisów i prywatnych rozmów. Przy ryzyku szkody zapisz pytanie do eksperta, wymagane kompetencje oraz decyzję i jej zakres.

## Kontrola wersji

1. Zapisz zestaw porównawczy z index.json, pliku kursu, links.json oraz zależności w Atlasie i planie. Sprawdź `learning/review.json` i mapowanie źródeł na rozdziały. Nie edytuj ręcznie samych plików wynikowych.
2. Obecny generator numeruje rozdziały według kolejności. ID bloku zawiera skrót tekstu. Nawet korekta zdania może zmienić ID, a przesunięcie rozdziału może nadać stare ID innej treści. Wersja zależy od tekstu wejściowego i quizu. Pytania nie mają osobnego pola ID. Porównaj znaczenie oraz kolejność odpowiedzi i odwołania do rozdziałów.
3. Przed zmianą przygotuj syntetyczne zapisy rozpoczętego i ukończonego kursu. Obejmij BookmarkPosition, widziane bloki, rozdziały, datę ukończenia, próby, praktykę i wpis w planie. Sprawdź `Record.migrate(to:)` w `iOS/App/Learning.swift`. Archiwizacja prób w previousScores nie mapuje sama pozycji czytelnika.
4. Wyłącznie podczas prac nad integracją uruchom `python3 learning/build.py` w oddzielnej kopii repo z lokalnymi wejściami. Generator zapisuje także grafiki. Porównaj wynik semantycznie i sprawdź niepowiązane zmiany. Zachowaj tożsamość istniejących elementów. Jeżeli nie da się tego zapewnić, opracuj jawne odwzorowanie i test przed scaleniem.
5. Sprawdź A → B → ponowne otwarcie B → A. Poprzednie wyniki mają zostać pod właściwą wersją, powrót ma odtworzyć próby, a ponowne otwarcie nie może dublować zaliczeń. Potwierdź dostępność zakładki, następnego kroku, kursu z Atlasu i praktyki w planie. Sprawdź przypadek bez postępu. Oddziel test na prawdziwej parze wersji od ogólnego wyniku LearningTests.swift.
