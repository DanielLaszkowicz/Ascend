# Ascend

Pracuj na lokalnym checkoutcie. Przed zmianami sprawdź status Git i zachowaj cudze zmiany. Z katalogu roboczego z dowiązaniem do iOS przejdź do repo przez `cd "$(git -C iOS rev-parse --show-toplevel)"`. Wszystkie ścieżki poniżej są względem repo.

- Ekran, karta, nawigacja, typografia, ilustracja lub ruch → `$ascend-design-guardian`.
- Atlas, graf, odblokowanie, kamera, gest albo przejście z mapy → `$ascend-atlas-engineer`.
- Import wiedzy, redakcja lekcji, kurs, quiz lub wersja treści → `$alexandria-course-editor`.
- Przed zamknięciem większej zmiany lub wydania → `$ascend-release-auditor`.

Otwórz odpowiedni `.agents/skills/<nazwa>/SKILL.md`. Łącz reguły przy wspólnym zakresie. Referencje czytaj według potrzeb.

Projektuj i testuj wyłącznie na iPhonie 16 Pro Max. Zachowaj docelowy iOS z projektu (obecnie 17.0), tryb offline, wygląd Ascend, identyfikatory i zgodność zapisów. Zalecenia SwiftUI Pro sprawdzaj względem tej wersji. Liquid Glass tylko po świadomej decyzji projektowej, z kontrolą dostępności API i wariantem na iOS 17. Figma służy prototypom i porównaniom. Nie przesyłaj prywatnych danych ani projektu do usług zewnętrznych.
