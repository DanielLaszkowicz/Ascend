# Postęp Ascend 2.1
1. Audyt. Ekran startowy 2.0 zawierał stałe imię, zdjęcia, pasek XP, dwa źródła rekomendacji i brak wyboru daty. Zrzut w v21/QA/Before.png. Misje pozostają w ProgressData współdzielonym z WidgetKit. Zapis kursów w Journal pozwala rozszerzyć ćwiczenia bez tworzenia drugiej kopii ich stanu. Wykorzystujemy Plate, CourseTile, Reader, SaveCard oraz istniejące SF Symbols.
2. Wspólna paleta, powierzchnie, nagłówki, ilustracje i akcenty. Kontrola składni Swift.
3. Układ Dzisiaj. Nagłówek, wybór tygodnia, główny priorytet, lekkie grupowanie wierszy. Sprawdzono składnię modułów.
4. Planer i formularz. Dodano powtarzanie obliczane dla wskazanej daty i wyjątki, lokalne przypomnienia i zmianę kolejności. Uruchomiono testy zgodności Journal.
5. Silnik dnia. Osobno wyliczane sekcje, tryby, krótkie lektury i limit czasu. Modele przechodzą kontrolę typów. Scenariusze do testów po integracji.
6. Czytnik i Dzisiaj. Przypisanie ma klucz practice-<kurs>, data i wyjątki mieszkają w planerze, stan pozostaje w rekordzie nauki. Dodano przejście do ćwiczenia i quizu po lekturze. Kompilacja symulatora pomyślna.
7. Dodano lokalne refleksje, wnioski, jawne planowanie kolejnego dnia i opcjonalne podpowiedzi słownikowe. Sprawdzenie interfejsu w etapie 8.
8. Kontrola jakości. W symulatorze iOS 27.3 porównano wersję 2.0 z 2.1 na iPhonie 16 Pro Max. Sprawdzono także iPhone’a 17 i SE przy standardowym i powiększonym tekście. W kolejnych wersjach zmieniono odstęp obok inicjału, sposób układania ilustracji przy dużym tekście i wygląd krawędzi nad dolną nawigacją. Galeria obejmuje również wcześniejsze wersje testowe.

## Weryfikacja funkcjonalna

- A. Poranny widok, praktyka kursowa i wieczorne podsumowanie są sprawdzane oddzielnie. W teście interfejsu zapisano pustą refleksję, a zapis zawierający tekst oraz dobór kursu po ponownym odczycie danych sprawdzono w modelu.
- B. Interfejs pokazuje wybór czasu i propozycje na pięć minut. Test modelu potwierdza, że wykonanie wybranej propozycji usuwa ją z podpowiedzi i nie modyfikuje innych zadań. Sprawdzono także budżety 15, 30 i 60 minut.
- C. Testy modelu pokrywają utworzenie rutyny, sześć typów powtórzeń, wyjątki, zmianę przyszłych terminów, ponowny odczyt, pominięcie i dwa różne terminy przypadające na jeden dzień. Sprawdzono przejścia czasu w strefie Europe/Warsaw i przełom roku.
- D. Test czytania obejmuje ponowne otwarcie kursu z Dzisiaj po restarcie, przypisanie ćwiczenia, quiz, ukończenie, oznaczenie wykonania w planie i cofnięcie go w kursie. Porównano miejsce czytania na zrzutach.
- E. W interfejsie wybrano Lekki. Test modelu sprawdza limit trzech działań i identyczną listę po powrocie do trybu standardowego.

Testy regresji objęły 30 kursów, 98 pytań, 688 bloków, 31 krótkich lektur, katalog ilustracji, 182 dni programu, 234 zadania, mapę 78 tematów oraz logikę widżetów. Starszy zapis odtworzono w odizolowanym magazynie testowym. Weryfikacja nie wymagała dostępu do prywatnych danych telefonu.

## Przed wydaniem

Sprawdzić VoiceOver, obsługę jedną ręką, przeciąganie wierszy i doręczenie powiadomień na fizycznym iPhonie. Wykonać pomiary wydajności i test aktualizacji na kopii długiej historii. Zrzuty przy dużym tekście pokazują naturalnie mniejszy fragment planu. Widżet nadal prezentuje oryginalny harmonogram programu. Przed wprowadzeniem wspólnego planera w widżetach zdefiniować zakres udostępniania prywatnych zadań.

## Wynik końcowy testów interfejsu

Na symulatorze iPhone’a 16 Pro Max przebieg Day2 zakończył się wynikiem 3/3 w 206 s. Uruchomiono testEditorial, testRoutineDay i testToday. Przesunięcie dotyczyło przygotowanej rutyny. Po restarcie na kolejny dzień przypadały oba odrębne wystąpienia, a poprzedni dzień był wolny od przesuniętego wpisu. Wiersze mają ten sam tytuł, więc warto w przyszłości dodać podpis z datą źródłową. Nie uruchamiano w tym przebiegu testFreshSimulator ani testCategories. Nie wszystkie kroki A–E były odtwarzane jako jedna ciągła sesja.

Wersja Debug na fizyczny iPhone z rozszerzeniem widżetów skompilowała się poprawnie. Podpis pakietu zweryfikowano wraz z rozszerzeniem. Wersji 2.1 nie instalowano na telefonie.
