# Ascend / Odkrywaj 3.0

## Kompozycja

Odkrywaj korzysta z jednej pionowej listy LazyVStack. Kategoria i nagłówek pozostają nad listą. Pod dolną krawędzią listy jest 18 pt wygaszenia, a pod ostatnim artykułem 44 pt odstępu. TabView pozostaje natywny. Magazynowy wariant PageHeader stosuje systemowy krój 34 pt Bold. Pozostałe zakładki zachowują własne nagłówki.

EditorialBlock wykorzystuje dwie niezależne kolumny. Tekst ma pierwszeństwo i odstęp 12 pt od ilustracji. Tytuły używają SF Pro Semibold 20 lub 24 pt z Dynamic Type. Opis to subheadline, metadane to caption. Od rozmiaru xxLarge AnyLayout przenosi rysunek pod opis. Przycisk zakładki jest oddzielnym celem dotykowym 44 × 44 pt. Ilustracja jest dekoracyjna. Wysokości są minimami i rosną wraz z tekstem.

| Pole layout | Zastosowanie | Min. wysokość | Grafika |
| --- | --- | --- | --- |
| standard | Jedna konkretna umiejętność lub wyjaśnienie | 152 pt | 112 pt |
| featured | Warsztat, dłuższy przykład lub materiał przekrojowy | 200 pt | 146 pt |
| text | Reguła, refleksja lub brak trafnego rysunku | Według treści | Brak |

Karty mają tło #101012, promień 18 pt, obrys biały 0,7 pt o kryciu 6%, margines listy 17 pt, przerwę 11 pt i wewnętrzny odstęp 16–17 pt. Brak efektów na samych ilustracjach. Nie stosuj kadrowania wypełniającego ani przesuwania rysunków pod tekst.

## Redakcja

W Shared/base.json zachowuj stabilne id, title, summary i body. Pisz osobne blockTitle i teaser. Nazwij konkretną sytuację, czynność lub wybór. W opisie podaj jedno pytanie, porównanie albo ćwiczenie, które artykuł rozwiązuje. Nie powtarzaj nagłówka. Nie dodawaj liczb i obietnic bez pokrycia. Zapisz layout przy artykule. Po zmianie kolejności sprawdź sąsiedztwo wyróżnień zarówno w całej liście, jak i w każdym filtrze.

W tej wersji nie ma generatora AI. Przyszły generator powinien dostać wynik choices(category:) i powyższe reguły redakcyjne. Może zwrócić null lub illustrationId z tej listy. Przykład fragmentu danych:

```json
{"id":"opening","area":"sales","layout":"featured","blockTitle":"Pierwsze 15 sekund rozmowy","teaser":"Od którego szczegółu zacząć telefon do klienta?","illustrationId":"kariera-telefon"}
```

## Dobór grafiki

App/Resolver.swift odrzuca zduplikowane id, niedozwolone ścieżki i obce kategorie. Stare area mapują się na kategorie ilustracji. Zarówno dating, jak i social korzystają z relacje. Prawidłowy jawny wybór ma pierwszeństwo przed zapisem w UserDefaults. Pozostałe artykuły są dopasowane według tematu, tagów, synonimów i kontekstu. Przy remisie liczą się ostatnie 8 grafik, liczba użyć i id. Wariant text pomija ilustrację. Starsze wpisy bez layout mają standardową kompozycję albo tekst, jeśli nie ma dopasowania. Zapisane artykuły nadal odwołują się do id artykułu.

## Biblioteka

Nowe oryginały znajdują się w oddzielnym pakiecie źródłowym Masters. Pierwsze 64 zachowują dotychczasowe id. Dodatkowe 10 obejmuje 6 motywów Relacji, 3 motywy konsultacyjne i perfumy. Referencją był zatwierdzony arkusz JPG 2A. Każdy nowy obraz wygenerowano osobno. Master ma przezroczystość, format kwadratowy i co najmniej 1024 px. W produkcji są tylko dwa pliki na motyw, 320 × 320 dla @2x i 480 × 480 dla @3x. ImageIO dekoduje odpowiedni wariant na żądanie. NSCache ma limit kosztu 12 MiB. Rysunki są dostępne offline.

Kolory akwareli to zgaszona lawenda #9782AA, jadeit #548F80, ochra #C4954B, stalowy niebieski #668BA8 i terakota #B77D6B. Metadane używają jaśniejszych odcieni dla kontrastu na ciemnym tle.

## Dodawanie rysunku

1. Obok katalogu iOS umieść katalog v3 z pakietu źródłowego. Zapisz przezroczysty master jako v3/Masters/<id>.png. Zachowaj sylwetkę i 12–16% marginesu. Nie powiększaj małych wycinków jako zamiennika źródła.
2. W App/Editorial2A/manifest.json dodaj unikalny id z prefiksem kategorii, category, tags i opcjonalnie synonyms. Ustaw file na Production/<id>@3x.png, a retina2 na Production/<id>@2x.png.
3. Z katalogu nadrzędnego uruchom poniższe polecenia. Opcja --force ponownie przetwarza także już istniejące pliki. Skrypt zachowuje proporcje, w razie potrzeby powiększa przezroczysty margines i zapisuje warianty w sRGB.
4. Sprawdź raport Unused. Nieużywane motywy są rezerwą redakcyjną. Osierocone pliki i powtórzone identyfikatory są błędem.
5. Otwórz galerię w konfiguracji Debug przez argument -IllustrationGallery. Filtruj według kategorii, wyszukuj tagi i stuknij rysunek, by obejrzeć go przy 80, 104 i 128 pt oraz w rzeczywistym bloku. Wersja Release nie zawiera galerii. Argument -DiscoverPreview otwiera listę w trybie Debug.

```sh
swiftc v3/prepare.swift -o v3/prepare
v3/prepare --force
bash iOS/Tests/check-art.sh
python3 v3/gallery.py
```

Przed wydaniem sprawdź AscendFlow/testEditorial, krańce listy, filtry, zapisane artykuły, rozmiary dostępności oraz iPhone SE i Pro Max. Przechowuj Masters poza zasobami targetu. Folder App/Editorial2A jest kopiowany do aplikacji jako folder Xcode. Nie trzeba dodawać osobnych referencji dla każdego pliku.
