# Ascend • iPhone 16 Pro Max

## Widżet bez Xcode

Na telefonie otwórz https://danny-ascend.vercel.app/widgets.html. Jeżeli po zalogowaniu pojawi się mapa, wejdź w menu, profil na dole i „Widżety na iPhone’a”. Skopiuj skrypt do aplikacji Scriptable, uruchom go, dodaj widżet Scriptable i wskaż skrypt Ascend. Mały pokazuje poziom, średni zadania. Stuknięcie otwiera skrypt. Udostępnienie wyniku otwiera menu iOS, w którym możesz ręcznie wybrać Telegram. Nie ma bota ani wysyłki automatycznej. iOS steruje częstotliwością aktualizacji.

Wersja internetowa, Scriptable i projekt Swift mają oddzielne zapisy. Eksport z profilu strony obejmuje również prywatne wpisy, więc trzymaj JSON w prywatnym folderze. W Scriptable wybierz „Wczytaj postęp z JSON”. Eksport Scriptable można potem wczytać w natywnej aplikacji. Import obejmuje kroki programu, pomija własne zadania i zdjęcia. Nie przenosi się automatycznie w drugą stronę.

## Natywny projekt

Wersja robocza dla iOS 17 lub nowszego, pionowa, SwiftUI + WidgetKit + App Intents. Zawiera widok dnia, siedem obszarów, zależności, szczegóły zadań, wiedzę, produkty, wybór celu, systemowe udostępnianie wyniku i import JSON. Galeria, budżet, dziennik i feed pozostają w wersji WWW. Widżety i aplikacja zapisują postęp w lokalnym pęku kluczy we wspólnej grupie Keychain Sharing. Po restarcie odblokuj telefon. Dane lokalne nie wymagają bota, serwera ani kluczy Vercela.

1. Na Macu zapewnij wolne miejsce na pełny Xcode i wybrany runtime iOS. Zainstaluj Xcode z App Store, uruchom go i w Settings → Locations ustaw Command Line Tools na Xcode.
2. Otwórz Ascend.xcodeproj. Nie musisz instalować generatora XcodeGen. Do pierwszego testu wybierz schemat Ascend i symulator iPhone 16 Pro Max. Uruchom przez ⌘R.
3. Projekt ma ustawiony Personal Team i automatyczne podpisywanie. Podłącz telefon do Maca, wybierz go w Xcode i uruchom schemat Ascend przez ⌘R. Jeśli iOS poprosi o zaufanie, w Ustawienia → Ogólne → VPN i zarządzanie urządzeniem wybierz własne konto deweloperskie i potwierdź zaufanie. Przy odnowieniu podpisu zachowaj identyfikatory i zespół.
4. Podłącz iPhone’a, zaakceptuj zaufanie i włącz Developer Mode, jeśli iOS o to poprosi. Wybierz telefon w Xcode, uruchom aplikację przynajmniej raz. Dodaj widżety Ascend z galerii iOS.
5. Sprawdź zaliczenie jednego zadania, 10 XP, odświeżenie małego widżetu, otwarcie misji oraz cofnięcie. Sprawdź blokadę ekranu, zmianę dnia, duży tekst, VoiceOver i widoczność prywatnych danych. Widżet okrągły pokazuje sam poziom.

## Testy na Macu

Xcode 27.3 i środowisko iOS 27.3 są zainstalowane. Do otwarcia wirtualnego urządzenia użyj Device Hub. W aplikacji wybierz Profil → Podgląd widżetów. Pokazuje on te same komponenty SwiftUI z bieżącym postępem. Dodawanie i obsługę przycisków na ekranie początkowym trzeba sprawdzić osobno.

W schemacie Ascend uruchom test AscendFlow wyłącznie na świeżym symulatorze. Test zakłada początkowe 0 XP i zapisuje zrzuty w raporcie Xcode. Testy logiki są niezależne od symulatora. Aby je powtórzyć, uruchom w katalogu iOS

```
swiftc Shared/Plan.swift Tests/main.swift -o ../verifyPlan && TZ=Europe/Warsaw ../verifyPlan
```

Archiwum zawiera źródła. Kompilacja na urządzenie z CODE_SIGNING_ALLOWED=NO sprawdza poprawność projektu. Instalacja na prywatnym telefonie wymaga podpisania obu modułów.

## Mapa i śledzona misja

Mapa grupuje tematy według zależności w danym obszarze. Złoty znacznik oznacza wykonany temat, pomarańczowy wskazuje dostępny, a kłódka oznacza brakujące wymagania. Wybierz temat, aby zobaczyć także wymagania z innych obszarów. Stuknij „Śledź misję”, aby widżet aktywnej misji prowadził przez wymagane kroki. Dzisiejsza lista pozostaje bez zmian do kolejnego dnia.

Testy logiki sprawdzają kompletność wszystkich 78 tematów, kolejność wymagań, śledzenie celu i powrót do planu dnia. Podgląd SwiftUI dla macOS ma szerokość 440 punktów i przykładowy postęp. Właściwy układ na iOS wymaga osobnego sprawdzenia.

## Dzisiaj i nauka w 2.1

Wszystkie nowe ekrany powinny korzystać z [systemu wizualnego](docs/DESIGN_SYSTEM.md). [Architektura Dzisiaj](docs/TODAY_ARCHITECTURE.md), [planer](docs/DAILY_PLANNER.md), [rutyny](docs/ROUTINES.md), [personalizacja](docs/PERSONALIZATION_ENGINE.md) i [integracja nauki](docs/LEARNING_INTEGRATION.md) opisują działanie wydania.

W Dzisiaj wybierz dzień i użyj plusa przy planie. Stuknij kółko, aby oznaczyć wykonanie lub je cofnąć. Stuknij tytuł, aby edytować. W menu Dostosuj znajdziesz tryb dnia, priorytet, harmonogram, zaległości i podsumowanie. Widżety nadal pokazują program Ascend. Własne zadania i refleksje pozostają w aplikacji.

Odkrywaj udostępnia ścieżki, kursy i bibliotekę wcześniejszych artykułów. Pod lupą znajdziesz wyszukiwanie, a pod ikoną zakładki zapisane materiały. Na końcu kursu możesz zaplanować ćwiczenie. Udostępnianie wyniku oraz ustawienia imienia są w Profilu.

Testy logiki uruchom z katalogu iOS poleceniami `bash Tests/check-planner.sh`, `bash Tests/check-learning.sh` oraz `bash Tests/check-art.sh`. W wersji Debug na symulatorze zmienna środowiskowa ASCEND_DAY_PREVIEW wybiera odizolowany scenariusz. Obsługiwane wartości to Morning, Afternoon, Evening, Light, Focus, Empty, Completed, Many, Long, InProgress, FocusDone, TaskEditor, RoutineEditor, Review, Calendar i Time. Rozmiar tekstu wybierz w ustawieniach dostępności symulatora.

## Zdrowie
Sekcja zawiera lokalny katalog z 22.12.2026. Ceny pochodzą z ofert DOZ i cennika Synevo Łódź. Nie aktualizują się automatycznie. Wyszukiwarka obejmuje wszystkie kategorie. Przycisk „Zapisz na wizytę” dodaje kartę do Pytań na tym urządzeniu. Pytania nie trafiają do udostępnianego wyniku ani widżetów.

## Grudniowa zmiana wyglądu
Odkrywaj zawiera przewijane karty, kategorie oraz dostęp do pełnej biblioteki pod lupą i zakładką. W Ascend wybierz temat z planu dnia i otwórz go dolnym przyciskiem. Ikona warstw otwiera pełne drzewo. Połączenia na ekranie skrótu grupują dzisiejsze tematy. Właściwe wymagania sprawdzisz w pełnym drzewie.

Odkrywaj zawiera 89 artykułów offline. Przewijaj pionowo i stuknij blok, aby przeczytać tekst. Źródła znajdziesz po rozwinięciu sekcji pod tekstem.

## Atlas kompetencji w 2.2

W zakładce Ascend stuknij obszar, symbol kompetencji i strzałkę w panelu. Możesz też wyszukać nazwę lupką. Celownik przywraca środek, dłuższe przytrzymanie pozwala wrócić do całej mapy albo ostatniej kompetencji. W Warstwach są filtry, lista i starsze tematy. W szczegółach kompetencji można otworzyć kurs i zaplanować praktykę. [Checkpoint 2.2](docs/ASCEND_2_2_CHECKPOINT.md) zawiera opis implementacji i wyniki testów.
