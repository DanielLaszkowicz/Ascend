# Dostępność • iPhone 16 Pro Max

## Wynik dla pełnych kolorów

Zmierzone z wartości sRGB w [Design.swift](../../iOS/App/Design.swift). Dla kanału x = składowa / 255, liniowa wartość to x / 12,92 do 0,04045, powyżej ((x + 0,055) / 1,055)^2,4. Luminancja Y to suma kanałów liniowych ważona 0,2126, 0,7152 i 0,0722. Podano (Y jasnego + 0,05) / (Y ciemnego + 0,05). Próg roboczy dla drobnego tekstu wynosi 4,5. Wynik nie obejmuje przezroczystości, materiałów, ilustracji i etykiet systemowych.

|Tekst / tło|black|surface|secondary|raised|
|---|---:|---:|---:|---:|
|text|19,29|17,46|16,74|15,77|
|detail|10,66|9,64|9,25|8,71|
|muted|7,16|6,48|6,21|5,85|
|accent|9,79|8,86|8,49|8,00|
|success|9,03|8,17|7,84|7,38|

Dla wypełnienia accent stosować ciemny napis. Jasny text na accent osiąga jedynie ok. 1,97. To ograniczenie systemu, a nie stwierdzenie obecności takiego przycisku w aplikacji.

## Odbiór przyszłej zmiany

|Priorytet i miejsce|Fakt z odczytu|Ryzyko i test akceptacyjny|
|---|---|---|
|P2 Today.swift:38–41|Tydzień ma datę, liczbę i wybranie, ale ogranicza Dynamic Type do xxLarge.|Przy AX5 użytkownik może nie odczytać cyfry. Sprawdzić przewijaną listę z pełnymi datami i zachowanie wybranego dnia przy zmianie rozmiaru.|
|P2 Today.swift:114–121|Pole 44 × 54 pt. Etykieta „Zalicz krok” powtarza się bez nazwy zadania.|Przejść rotorem przez same przyciski. Każdy ma identyfikować akcję i zadanie, np. „Zalicz krok, spacer”. Po cofnięciu fokus ma pozostać w tym samym wierszu.|
|P2 SkillMap.swift:711–737|Po ustaniu gestu węzły otrzymują nazwę, rolę i zaznaczenie. Ramka jest przycinana do płótna.|Sprawdzić fokus przy krawędzi i zmianie skali. Podać także stan blokady i postępu. Bez pinch da się dotrzeć przez listę i wyszukiwarkę.|
|P2 Lesson.swift:52–66,140–147|Nagłówki mają rolę i skalę, pasek respektuje ograniczenie ruchu.|Sprawdzić rotor nagłówków, odczyt procentu, kolejność feedbacku quizu oraz powrót do tego samego bloku po zmianie skali.|
|P3 Editorial.swift:34, Today:60|Dekoracja ukryta dla VoiceOver. Priorytet przełącza układ pionowy.|Sprawdzić, czy grafika przekazująca wiedzę ma odpowiednik w tekście. Przy AX5 tytuł, akcja i czas muszą być dostępne bez kadrowania.|
|P2 Health.swift:88–105|Opis, ryzyko i pytanie są tekstowe. Etykieta linku domyślnie pokazuje host.|Przy wielu adresach tej samej domeny nadać unikatowe nazwy źródeł. Sprawdzić identyfikację linku i dostęp do ostrzeżenia offline.|

Nie certyfikowano działania VoiceOver, rotora, Switch Control, redukcji ruchu ani trybu zwiększonego kontrastu. Selekcja przez XCTest nie zastępuje testu z lektorem.

## Potwierdzenie wizualne z symulatora

W 13-Profile.png (katalog lokalny wskazany w [próbach](02-RUNTIME.md)) pod tytułem „Widżety” widnieje aktywny odnośnik „Nauka i preferencje”. Wygląda podobnie do przygaszonej informacji pomocniczej, podczas gdy sąsiedni „Podgląd widżetów” jest pomarańczowy. To P2 ryzyko odczytania pierwszego odnośnika jako niedostępnego, bez wniosku o niespełnieniu progu kontrastu. Przenieść odnośnik do osobnej sekcji, dodać systemową wskazówkę przejścia i sprawdzić jego osiągalność w kontroli VoiceOver. Zachować łatwy dostęp do harmonogramu.

## Zaznaczenie i ocena odpowiedzi

Na 30-Quiz.png po zaznaczeniu błędnej odpowiedzi przy niej pozostaje symbol ✓, a właściwy wariant jest pomarańczowy i ma puste kółko. Niżej widać komunikat „Spróbuj inaczej”, powtórzenie poprawnej treści, uzasadnienie i powrót do rozdziału. To zgodne z Lesson.swift:313–328, gdzie znacznik zależy od wyboru, a kolor od poprawności. P2 znak ✓ może zostać odczytany jako zaliczenie. Po sprawdzeniu dodać podpisy „Twój wybór” i „Poprawna odpowiedź”, a w VoiceOver podać obie wartości. Przed sprawdzeniem nie ujawniać odpowiedzi. Po sprawdzeniu kierować fokus na feedback, zachowując możliwość powrotu do materiału. Test regresji obejmuje poprawny i błędny wybór, odpowiedź wielokrotną, przejście dalej i powtórkę.

## Potwierdzony problem przy największej kategorii tekstu

P2 • odrębna kopia próby UI uruchomiła tę samą aplikację z argumentem -UIPreferredContentSizeCategoryName UICTContentSizeCategoryAccessibilityXXXL i stanem Morning. Na probe-AX5.png wyraźnie powiększony tekst „Dostosuj” dzieli się na trzy linie („Do-”, „sto-”, „suj”), a daty zostają małe. Na probe-AX5Scrolled.png opis urywa się na „klien…”, chociaż przycisk Rozpocznij jest osiągalny po przewinięciu. Porównanie z 01-Morning.png dotyczy tej samej zawartości demonstracyjnej. To kontrola przez argument startowy. Nie modyfikowano ustawień telefonu.

W Today.swift:277–305 zastosować pionowe ułożenie sumy czasu i akcji przy rozmiarach dostępności lub ViewThatFits z pełnym tekstem. Dla priorytetu w Today.swift:84 usunąć ograniczenie trzech linii przy dużej skali i pozostawić pełny opis w szczegółach. Sprawdzić tę samą próbę, długie imię, długi tytuł, zawijanie słów i powrót z edytora. Nie zmniejszać całej typografii.
