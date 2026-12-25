const kit=[["Navigation/Bar", "P D", "Nazwa miejsca i powrót do rodzica", "Root → NavigationStack i toolbar"], ["Navigation/Tabs", "P S", "Stałe obszary, osobna historia", "Root → TabView z trwałymi tagami"], ["Header/Page", "P", "Jeden tytuł, akcje obok", "PageHeader → HStack z nagłówkiem"], ["Header/Section", "X P", "Rozwiń grupę, odczytaj liczność", "+ DisclosureGroup"], ["Input/Search", "P L E", "Szukana fraza i wyczyszczenie", "SearchLine → TextField"], ["Input/Category", "S P", "Jeden filtr obszaru, dostępne „Wszystkie”", "CategoryBar → ScrollView i Button"], ["Input/Segment", "S P D", "Zmiana reprezentacji tych samych danych", "+ Picker segmented"], ["Button/Primary", "P D L", "Jedna decyzja, ciemny napis", "+ ButtonStyle z accent"], ["Button/Secondary", "P D", "Alternatywa lub odłożenie", "+ Button na interactive"], ["Button/Icon", "P S D", "Zakładka z nazwą aktualnej czynności", "SaveLesson → Button z Label"], ["Card/Course", "P C K", "Otwórz kurs lub kontynuuj, zakładka osobno", "CourseTile → NavigationLink obok Button"], ["Card/Article", "P S", "Otwórz konkretny tekst, zapisz", "ReadingRow i SaveCard"], ["Card/Mission", "P C K E", "Najbliższy krok i przyczyna blokady", "DailyFocusCard → osobne przyciski"], ["Row/Routine", "P C D", "Zmień jedno wystąpienie lub otwórz serię", "PlannerRow → Button i menu"], ["Row/Habit", "P C", "Zapisz próbę dnia, pokaż tydzień", "+ Toggle i ActivityStrip"], ["Progress/Bar", "C L", "Ułamek rozdziałów z mianownikiem", "+ ProgressView z wartością tekstową"], ["Progress/Ring", "C", "Postęp jednego celu, brak danych to opis", "Dashboard → Gauge"], ["Calendar/Week", "P S", "Dzień lokalny, dziś i wybór odrębne", "WeekStrip → przyciski z pełną datą"], ["Calendar/Date", "S D", "Termin planu, anulowanie nie zapisuje", "+ DatePicker"], ["Data/Stat", "L E", "Liczba z jednostką i okresem", "+ Text.monospacedDigit i accessibilityValue"], ["Notice/Banner", "E P", "Ostrzeżenie o zapisie, otwórz pomoc", "Root → safeAreaInset"], ["Sheet/Bottom", "X", "Kontekst nad treścią, powrót bez utraty pozycji", "+ sheet z presentationDetents"], ["Sheet/Full", "D E", "Długi formularz z anulowaniem i zapisem", "+ fullScreenCover z NavigationStack"], ["Navigation/Toolbar", "P D S", "Akcje bieżącego ekranu", "+ ToolbarItem"], ["Quiz/Option", "P S D", "Odpowiedź przed zatwierdzeniem", "+ CourseReader → Button z isSelected"], ["Quiz/Feedback", "C E X", "Konsekwencja wyboru i uzasadnienie", "+ CourseReader → Label i Text"], ["Reader/Knowledge", "X", "Teza, przykład i źródło", "+ EditorialBlock → VStack"], ["Reader/Exercise", "P C E", "Decyzja o dodaniu praktyki do dnia", "PracticePanel → Button"], ["Health/Evidence", "P X", "Jakość źródła i data przeglądu", "+ DisclosureGroup"], ["Card/Product", "P S X", "Dla kogo, ograniczenia i cena ze źródłem", "+ NavigationLink i osobny zapis"], ["Card/Health", "P X K", "Informacja, status recenzji, granice zastosowania", "+ HealthHub i HealthDetail"], ["Atlas/Node", "P S K C", "Kompetencja, wymagania i postęp", "SkillMap.swift → renderer i równoważny wybór z listy"], ["Atlas/Connection", "S K", "Linia hierarchii, relacji lub wymagania z opisem przy celu", "SkillMap.swift → Core Graphics"], ["Atlas/Detail", "X K C", "Wybrany węzeł i możliwa praktyka", "SkillDetail → sekcje i akcje"], ["State/Empty", "P", "„Brak zapisanych kursów”, przejdź do katalogu", "+ ContentUnavailableView"], ["State/Loading", "L", "Odczyt lokalny, znany zakres jeśli dostępny", "+ ProgressView z opisem"], ["State/Error", "E P", "„Nie zapisano”, spróbuj ponownie", "+ Label i Button"], ["State/Offline", "P", "Tylko dla zewnętrznego źródła, pokaż lokalny materiał", "+ Link oraz Text"], ["State/Completion", "C P", "Potwierdzenie i kolejny krok lub koniec", "+ Label i Button"]];
const tokens={
  "version": "3.0-draft",
  "color": {
    "background": "#050505",
    "surface": "#101012",
    "hero": "#161618",
    "elevated": "#1B1B1F",
    "interactive": "#212126",
    "primary": "#F6F2EA",
    "secondary": "#B8B8C0",
    "muted": "#96969F",
    "accent": "#F59D43",
    "pressed": "#DD8734",
    "success": "#8CB39A",
    "warning": "#E9B969",
    "error": "#F38F8F",
    "information": "#91B9DA",
    "disabled": "#777780",
    "category": {
      "Wygląd": "#B39BC5",
      "Styl": "#83B3A4",
      "Kariera": "#D4A55C",
      "Relacje": "#C68D79",
      "Forma": "#83A7C6",
      "Zdrowie": "#8CB39A",
      "Osobiste": "#B8B8C0"
    },
    "ink": "#050505",
    "divider": "#FFFFFF14",
    "overlay": "#00000099"
  },
  "type": {
    "Display": {
      "size": 40,
      "line": 46,
      "weight": "bold",
      "relativeTo": "largeTitle",
      "design": "default",
      "usage": "Wynik końcowy"
    },
    "Large_Title": {
      "size": 34,
      "line": 41,
      "weight": "bold",
      "relativeTo": "largeTitle",
      "design": "default",
      "usage": "Nazwa zakładki"
    },
    "Title_1": {
      "size": 28,
      "line": 34,
      "weight": "semibold",
      "relativeTo": "title",
      "design": "default",
      "usage": "Priorytet dnia"
    },
    "Title_2": {
      "size": 22,
      "line": 28,
      "weight": "semibold",
      "relativeTo": "title2",
      "design": "default",
      "usage": "Sekcja"
    },
    "Title_3": {
      "size": 20,
      "line": 25,
      "weight": "semibold",
      "relativeTo": "title3",
      "design": "default",
      "usage": "Karta"
    },
    "Headline": {
      "size": 17,
      "line": 22,
      "weight": "semibold",
      "relativeTo": "headline",
      "design": "default",
      "usage": "Główna akcja"
    },
    "Body": {
      "size": 17,
      "line": 22,
      "weight": "regular",
      "relativeTo": "body",
      "design": "default",
      "usage": "Treść wiersza"
    },
    "Callout": {
      "size": 16,
      "line": 21,
      "weight": "regular",
      "relativeTo": "callout",
      "design": "default",
      "usage": "Objaśnienie"
    },
    "Subheadline": {
      "size": 15,
      "line": 20,
      "weight": "medium",
      "relativeTo": "subheadline",
      "design": "default",
      "usage": "Drugi poziom"
    },
    "Footnote": {
      "size": 13,
      "line": 18,
      "weight": "regular",
      "relativeTo": "footnote",
      "design": "default",
      "usage": "Źródło i data"
    },
    "Caption": {
      "size": 12,
      "line": 16,
      "weight": "semibold",
      "relativeTo": "caption",
      "design": "default",
      "usage": "Krótki podpis"
    },
    "Editorial_Heading": {
      "size": 26,
      "line": 33,
      "weight": "semibold",
      "relativeTo": "title",
      "design": "serif",
      "usage": "Rozdział"
    },
    "Reading_Body": {
      "size": 19,
      "line": 29,
      "weight": "regular",
      "relativeTo": "body",
      "design": "default",
      "usage": "Lektura"
    },
    "Numerical_Statistics": {
      "size": 32,
      "line": 38,
      "weight": "bold",
      "relativeTo": "largeTitle",
      "design": "rounded",
      "usage": "Licznik z monospacedDigit"
    }
  },
  "space": {
    "meta": 4,
    "icon": 8,
    "controls": 12,
    "gap": 16,
    "inset": 18,
    "padding": 20,
    "sections": 24,
    "reader": 24,
    "buttonX": 16,
    "buttonY": 12
  },
  "radius": {
    "card": 22,
    "hero": 24
  },
  "hit": 44,
  "motionMs": {
    "press": 160,
    "layout": 200,
    "fit": 360,
    "settle": 160,
    "feedback": 180,
    "completion": 280
  }
}