# Dane kompetencji

Źródłem powiązań jest SkillGraph.manifest w App/Skills.swift. Kod odczytuje identyfikatory z istniejącego indeksu Academy i tematów Shared/base.json. Generator learning/build.py nadal jest właścicielem treści kursów. Ponowne generowanie lekcji nie nadpisuje manifestu Atlasu.

Każdy wiersz ma pola oddzielone znakiem pionowej kreski.

| Pole | Znaczenie |
|---|---|
| ID | Stała nazwa techniczna. Przedrostek # otwiera dziedzinę, > gałąź, + oznacza węższą umiejętność, * etap, brak znaku zwykłą kompetencję |
| Tytuł | Polska nazwa na mapie i liście |
| Ilustracja | ID Editorial2A lub pojedynczego atlasowego imageset |
| Symbol | Nazwa SF Symbol dla małej reprezentacji |
| Opis | Krótkie zadanie lub cel umiejętności |
| Kursy | ID Academy oddzielone spacjami. Pierwszy nieukończony jest kolejnym krokiem |
| Tematy | ID wcześniejszego programu. Z każdego tematu pobierane są jego rzeczywiste kroki i reguły dostępu |
| Powiązania | Inne ID w kolejności ważności |

Aby dodać kompetencję, dopisz wiersz po odpowiedniej gałęzi, pozostaw puste pola bez materiałów, wybierz ilustrację i symbol, wskaż sensowne sąsiedztwo. Wykonaj bash iOS/Tests/check-atlas.sh. Sprawdź również kadry przy trzech skalach. Nazwy wyświetlane można zmieniać bez zmiany ID.

Hierarchia liczy 89 połączeń rodzic–dziecko. 107 unikalnych par tematycznych obejmuje również odwołania do gałęzi i dziedzin. Dwa przeciwne wskazania tej samej pary liczymy raz. Kolejność lokalna uwzględnia najpierw relacje jawne, następnie rodzica i relacje zwrotne. Na płótnie są maksymalnie cztery najbliższe, w szczegółach cała lista. Słuchanie jest jedną kompetencją powiązaną między innymi z negocjacjami i sprzedażą.

Układ 2.2 ma pięć ustalonych regionów i trzy gałęzie na region. Kolejność w obrębie gałęzi wyznacza miejsce w rzędzie. Zmiana liczby regionów, czwarta gałąź albo znaczne zagęszczenie wymagają nowych punktów docelowych w SkillLayout. Przed zwiększeniem zbioru do 150–300 kompetencji trzeba rozdzielić gęste gałęzie na podgrupy.
