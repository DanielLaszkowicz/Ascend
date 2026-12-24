# Ascend • Ilustracje 2A

## Źródło i format

Biblioteka jest w App/Editorial2A. Xcode kopiuje folder do pakietu aplikacji. Za zgodą właściciela źródłem jest Ascend-2A-podglad.jpg, 1664 × 1664 px, 8 kolumn i 8 wierszy. Plik nie ma kanału alfa. Każdy rysunek zajmuje pełne pole 208 × 208. Zachowano oryginał. Identyfikatory i tagi opracowano lokalnie. Brak oryginalnego manifestu z ZIP-a uniemożliwia porównanie jego nazw.

manifest.json zawiera tablicę obiektów. Przykład pola arkusza i przyszłego osobnego pliku:

```json
[
  {"id":"wyglad-aparat","category":"wyglad","file":"Ascend-2A-podglad.jpg","cell":0,"tags":["aparat","zdjęcie"]},
  {"id":"styl-kapelusz","category":"styl","file":"kapelusz.png","tags":["kapelusz"],"synonyms":["fedora"]}
]
```

Numeracja cell biegnie od 0 do 63 wierszami od lewego górnego rogu. Drugi przykład przedstawia format rozszerzenia. Nie kopiuj tego fragmentu w miejsce całej biblioteki.

## Przepływ danych

Shared/Plan.swift dekoduje Resource ze starszymi oraz opcjonalnymi nowymi polami. App/Resolver.swift analizuje całą bazę w stałej kolejności. App/Editorial.swift wczytuje manifest raz przy pierwszym użyciu. Identyfikatory przypisań są lokalnie zapisane w UserDefaults pod kluczem ascend.editorial.2a. Stabilność zależy od niezmienności id wpisu i rysunku. Zmiana poprawnego, jawnego illustrationId ma pierwszeństwo przed pamięcią. Przy usunięciu pliku ponowne uruchomienie umożliwia nowe dopasowanie.

Najpierw sprawdzany jest jawny identyfikator, potem poprzedni wybór. Przy nowym doborze liczą się bezpośrednie tagi pasujące do tytułu, podkategorii i tagów wpisu, potem synonimy, zgodność streszczenia z treścią oraz słowa w treści. Kategoria rozstrzyga zbliżone trafienia. Opcjonalne general=true oznacza świadomie wybrany symbol całej kategorii. Obecna biblioteka nie narzuca takiego symbolu. Starsze wpisy hard wymagają jawnego wskazania albo uzupełnienia category, aby ograniczyć mylące skojarzenia. W pozostałych przypadkach zostaje wariant tekstowy. To lokalne reguły słownikowe, bez zapytań sieciowych.

Przy remisie resolver unika ostatnich ośmiu grafik, szczególnie ostatniej, następnie porównuje częstość i id. Późniejsze filtrowanie talii nie zmienia przypisań.

Paper w Odkrywaj używa EditorialIllustration. Arkusz JPG jest dekodowany przy pierwszym użyciu, pojedyncze pola są wydzielane bez obcinania marginesów. Core Image skaluje je metodą Lanczosa do 320 px na potrzeby Retina. Interpolacja nie przywraca detali źródła. NSCache przechowuje tylko wykorzystane obrazy z limitem kosztu 12 MiB. Rysunki są dekoracyjne. Standardowe 104 pt odpowiadają 312 px na ekranie 3×. Tło karty odpowiada ciemnemu tłu arkusza. Tekst można przewijać w pionie, a karty w poziomie.

## Dodawanie zasobów

1. Umieść kwadratowy PNG RGBA 320 × 320 w App/Editorial2A. Zachowaj marginesy, proporcje, grafitową fakturę i dyskretny akcent. Bez obwódek, napisów i dodatkowych kształtów tła.
2. Dodaj do manifestu unikalne id z prefiksem kategorii, category, względną ścieżkę file oraz niepustą listę polskich tags. Dla PNG pomiń cell. Dodaj opcjonalne synonyms. Nie zmieniaj istniejących id. Przy pełnej wymianie arkusza na PNG zachowaj id i usuń arkusz po wymianie wszystkich pól.
3. Z katalogu iOS wykonaj `bash Tests/check-art.sh`. Walidacja sprawdza metadane, kompletność arkusza, treść pól, wymiary, alfa PNG, duplikaty, brakujące i osierocone pliki. Unused oznacza poprawne ilustracje bez przypisania w aktualnej bazie, co nie blokuje kompilacji.
4. Uruchom test AscendFlow/testEditorial w symulatorze. W Xcode w Edit Scheme → Run → Arguments dodaj `-IllustrationGallery` w konfiguracji Debug. Stuknij rysunek, aby porównać 80, 104 i 128 pt oraz zobaczyć fiszkę. Wyłącz argument po kontroli. Opcjonalne `-DiscoverPreview` otwiera Odkrywaj. Zmienna środowiskowa ASCEND_PREVIEW wybiera indeks początkowej karty w Debug.

## Przyszły generator

W tym projekcie nie ma serwera AI. Serializuj wynik resolver.choices(category:"kariera") do kontekstu generatora. Zwróć dane w formacie:

```json
{"id":"article-001","category":"kariera","title":"Jak prowadzić rozmowę sprzedażową?","illustrationId":"kariera-headset","tags":["sprzedaż"]}
```

Generator może zwrócić null. Przekazuj wyłącznie id z bieżącej listy lub null. Resolver sprawdza istnienie id także po stronie aplikacji, przy braku lub błędzie używa lokalnego doboru. W starszych kartach pole area nadal działa. Utrzymuj stabilne identyfikatory artykułów przy aktualizacjach bazy.

W kompaktowej talii (szerokość poniżej 415 pt lub wysokość obszaru talii poniżej 560 pt) aplikacja stosuje 80 pt oraz mniejsze style Dynamic Type. Dłuższy tekst pozostaje przewijalny.
