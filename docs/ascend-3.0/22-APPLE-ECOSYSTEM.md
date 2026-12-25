# Ekosystem Apple • granice wdrożenia

## Weryfikacja lokalna 25.12.2026

[README](../../iOS/README.md#L15) opisuje Personal Team. [Projekt](../../iOS/Ascend.xcodeproj/project.pbxproj) używa automatycznego podpisywania, minimum iOS 17.0. Odczyt lokalnych profili przez security cms i plistlib bez eksportu identyfikatorów potwierdził dla aplikacji i rozszerzenia okres 21–28 grudnia 2026 UTC, zgodny prefiks, uprawnienie do grup pęku kluczy z wildcard i zero wpisów grup kontenerów. To migawka z dysku. Nie sprawdzano portalu, bieżącej ważności certyfikatu ani rzeczywiście podpisanego binarium na telefonie. [Zasady kont](https://developer.apple.com/help/account/basics/about-your-developer-account/) i [macierz uprawnień](https://developer.apple.com/help/account/reference/supported-capabilities-ios/).

[App](../../iOS/Config/Ascend.entitlements) i [rozszerzenie](../../iOS/Config/Widgets.entitlements) deklarują tę samą [grupę Keychain](https://developer.apple.com/documentation/security/sharing-access-to-keychain-items-among-a-collection-of-apps). P2 w [Plan.swift 133–176](../../iOS/Shared/Plan.swift#L133) prefiks zapisano na stałe. Po zmianie zespołu dostęp może zniknąć. Przed odnowieniem porównaj rozwinięte uprawnienia obu podpisów, zachowaj zespół i identyfikatory. Nigdy nie zastępuj nieczytelnej historii pustą. Rekord jest lokalny i wymaga pierwszego odblokowania po restarcie. App Groups nie są skonfigurowane. Przed planowaniem współdzielonych plików potrzebna jest weryfikacja obu profili dla konkretnej grupy. Bez niej pozostają obecne misje oraz wejścia do aplikacji.

## Kolejność decyzji

|Powierzchnia i dokumentacja|Stan i propozycja|Warunek i wariant zastępczy|
|---|---|---|
|[WidgetKit i App Intents](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities)|CheckMission ustawia wartość dla dnia i ID bez otwierania. Zachowaj tę wąską operację.|Po odczycie potwierdź zgodny dzień i dostępność kroku. Przy braku zapisu otwórz plan.|
|[Skróty](https://developer.apple.com/documentation/appintents/appshortcutsprovider)|Brak własnego dostawcy w przeszukanym Swift. Zacznij od „Wznów naukę” w procesie aplikacji. Nie wystawiaj surowych ID i dat użytkownikowi.|Brak ostatniej lekcji prowadzi do Odkrywaj. Test po restarcie i ze zmienioną wersją kursu.|
|[Powiadomienia](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app)|[DayEditor 5–45](../../iOS/App/DayEditor.swift#L5) lokalnie planuje rutyny na 32 dni, wybiera 60 najbliższych, używa neutralnej treści. To limity aplikacji. P2 ignorowane błędy dodania mogą pozostawić włączony przełącznik bez alertu.|Sprawdź odmowę i zmianę pory. Pokaż stan uprawnień i zachowaj zadanie bez powiadomienia.|
|[Tryb skupienia](https://developer.apple.com/documentation/appintents/setfocusfilterintent)|Eksperyment z filtrem „Praca” na życzenie. Brak implementacji wykrytej w Swift.|Po wyjściu odtwórz poprzedni filtr. Bez integracji wystarczy ręczny wybór dnia.|
|[Live Activities i Dynamic Island](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities)|Odłożyć do mierzonej sesji ćwiczeń. Limit aktywności 8 h wyklucza całodzienny panel. Widok zwarty pokazuje pozostały czas, rozwinięty daje powrót do sesji.|Po zakończeniu zamknij aktywność. Bez uprawnień użyj zegara w aplikacji. Bez push i serwera.|
|[StandBy](https://developer.apple.com/design/human-interface-guidelines/widgets)|Sprawdź systemSmall bez tła, przy czerwonym zabarwieniu i z dystansu. Bez danych osobistych.|Jedna liczba i etykieta. Bez osobnego ekranu aplikacji w poziomie.|

## Kryteria spójności

[HIG kart](https://developer.apple.com/design/human-interface-guidelines/tab-bars) i [NavigationStack](https://developer.apple.com/documentation/swiftui/navigationstack) wspierają rozdzielenie stałych obszarów od historii przejść. Zewnętrzny adres rozwiąż do dozwolonego celu, sprawdź ID lokalnie i ustaw stos właściwej zakładki. Aktualne [onOpenURL](../../iOS/App/Ascend.swift#L75) rozpoznaje temat, inne adresy schematu kieruje do Dzisiaj. Przed nowymi linkami ustal zachowanie przy otwartym edytorze z niezapisanym szkicem.

[HIG dostępności](https://developer.apple.com/design/human-interface-guidelines/accessibility) oraz [DynamicTypeSize](https://developer.apple.com/documentation/swiftui/dynamictypesize) są podstawą próby odbiorowej. Przy powiększeniu usuń drugorzędny opis przed zmniejszeniem tytułu. VoiceOver ma czytać czynność, wartość i cel, a stan musi działać bez rozróżniania barw. Sprawdź po zmianie stanu i w wariancie ukrytej treści. Wszystkie nowe integracje są propozycjami, bez zmian podpisu, kodu i danych.
