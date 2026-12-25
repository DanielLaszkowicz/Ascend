---
name: alexandria-course-editor
description: Użyj przy tworzeniu, aktualizacji lub imporcie wiedzy do Ascend z Alexandrii albo innych źródeł, redakcji materiałów, lekcji, kursów, ćwiczeń, quizów i migracji wersji Academy.
---

# Redakcja kursów Ascend

1. Zacznij od katalogu `iOS/App/Academy/index.json`, generatora `learning/build.py` i istniejącego pliku źródłowego kursu. Sprawdź `iOS/docs/LEARNING_ARCHITECTURE.md` oraz `iOS/docs/CONTENT_MIGRATION.md`. Określ, czy zadanie dotyczy dossier, szkicu, redakcji czy integracji. Nie uruchamiaj generatora na potrzeby samego audytu.
2. Traktuj Alexandrię jako bazę źródłową. Prowadź osobno dossier, rejestr źródeł, twierdzenia, materiał lekcji i zapisy postępów. Użyj [arkusza redakcji i migracji](references/redakcja.md). Odróżniaj dowód, hipotezę, praktykę branżową i anegdotę. Nie wymyślaj bibliografii, dat sprawdzenia ani statystyk. Materiały wymagające eksperta, w tym zdrowotne, skieruj do zatwierdzenia i pozostaw poza produkcją.
3. Dla każdej lekcji wyjaśnij co, dlaczego, kiedy, kiedy nie, jak zastosować, jak zmierzyć efekt i skąd to wiemy. Dodaj sytuację, wybór, konsekwencję, informację zwrotną i pytanie o zastosowanie w nowym kontekście. Usuń powtórzenia. Jeśli walidacja długości koliduje z jakością, zgłoś konflikt zamiast dopisywać wypełniacze.
4. Zachowaj ID kursu, rozdziałów i bloków oraz historię prób. Zidentyfikuj zmiany po generacji w izolowanej kopii. Każda zmiana ID lub wersji wymaga testu migracji. Zatrzymaj integrację przy utracie powiązań lub historii.
5. Planując kolejkę, zachowaj kolejność Kariera → Wygląd → Styl → Relacje → Forma → Zdrowie. Pierwszy pilotaż to istniejący sales3 „Słuchanie w praktyce”. Uruchom go dopiero przy osobnym zadaniu redakcyjnym.

## Warunek zakończenia

Dostarcz zakres, mapę twierdzeń do źródeł, przykładową decyzję z feedbackiem, status recenzji i listę niewiadomych. Przy integracji pokaż różnice ID i wersji, test migracji i wynik `bash iOS/Tests/check-learning.sh`. Nie oznaczaj materiału jako zatwierdzonego bez wymaganego przeglądu.
