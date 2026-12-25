# Pierwsza iteracja po 3.0

Najpierw obejrzyj [15 makiet](directions.png), otwórz [scenariusz 3](studio.html) i porównaj [stan aplikacji](02-RUNTIME.md). Do rozstrzygnięcia D02–D04. Przed odbiorem przejdź [prototyp właściciela](32-FIGMA-INDEX.md). Osobna zgoda jest konieczna przed zmianą produkcyjnego Swift. Poniższe polecenie ma zastosowanie dopiero po świadomym uruchomieniu następnego etapu.

## Prompt do skopiowania

> Rozpocznij Ascend 3.1 od zadań 03–06 i 08 z docs/ascend-3.0/29-BACKLOG.md. Na tym etapie zezwalam na zmianę produkcyjnego kodu Swift i testów wyłącznie w tym zakresie. Sprawdź git status, AGENTS.md, WORKLOG.md, 30-DECISIONS.md, 31-VERIFICATION.md i lokalne zmiany. Pracuj tylko na izolowanym iPhonie 16 Pro Max, zachowaj iOS 17, polski interfejs, offline, klucze i identyfikatory oraz zgodność danych. Nie zmieniaj schematów zapisu, grafu, kursów, podpisu i uprawnień. Nie instaluj na telefonie, nie publikuj ani nie wykonuj push.
>
> Zamroź syntetyczne stare zapisy. Najpierw odtwórz błąd edycji przy nieczytelnym dzienniku i sprawdź zachowanie po restarcie. Rozróżnij brak danych, błąd odczytu i błąd kodowania. Nie potwierdzaj nieudanego zapisu. Zacznij diagnostykę nawigacji od testFreshSimulator w AscendFlow.swift, wiersz 50. Porównaj drzewo, link i rzeczywisty stan po cofnięciu, nie usuwaj asercji. Określ kontrakt wystąpień i deduplikacji, wydziel parser tras i sprawdź start na zimno oraz z otwartym szkicem. Uzgodnij obietnicę widżetu misji z danymi i jego rzeczywistym adresem. Nie wprowadzaj drugiego źródła prawdy.
>
> Przed zamknięciem uruchom cztery skrypty iOS/Tests/check-*.sh, build oraz adekwatne XCTest na świeżym profilu. Sprawdź cofnięcie, ponowienie, północ, brak sieci, stare ID i niezmienność uszkodzonych bajtów. Udokumentuj dowody oraz kontrole pominięte. Zaktualizuj WORKLOG i zaproponuj zakres 07 oraz 09–14 po potwierdzeniu decyzji wizualnych.
