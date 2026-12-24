import XCTest

final class AscendFlow: XCTestCase {
    @MainActor
    func testFreshSimulator() throws {
        #if targetEnvironment(simulator)
        let app=XCUIApplication()
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launch()
        continueAfterFailure=false
        func capture(_ name:String) {
            let shot=XCTAttachment(screenshot:app.screenshot())
            shot.name=name
            shot.lifetime = .keepAlways
            add(shot)
        }
        let first = app.buttons["mission-1-0"]
        XCTAssertTrue(first.waitForExistence(timeout:20))
        XCTAssertEqual(first.label,"Zalicz krok")
        capture("Dzisiaj")
        app.tabBars.buttons["Zdrowie"].tap()
        XCTAssertTrue(app.buttons["health-Moje Zdrowie"].waitForExistence(timeout:6))
        capture("Badania")
        app.buttons["Suplementy"].tap()
        XCTAssertTrue(app.buttons["health-Kreatyna"].waitForExistence(timeout:5))
        app.buttons["Leki"].tap()
        app.buttons["health-Metylofenidat"].tap()
        XCTAssertTrue(app.staticTexts["Metylofenidat"].firstMatch.waitForExistence(timeout:5))
        capture("Leki")
        app.buttons["Zamknij"].firstMatch.tap()
        app.tabBars.buttons["Dzisiaj"].tap()
        first.tap()
        let xp=app.staticTexts.matching(NSPredicate(format:"label BEGINSWITH %@", "10 XP")).firstMatch
        XCTAssertTrue(xp.waitForExistence(timeout:5))
        app.terminate()
        app.launch()
        XCTAssertTrue(first.waitForExistence(timeout:15))
        XCTAssertEqual(first.label,"Cofnij wykonanie")
        first.tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format:"label BEGINSWITH %@", "0 XP")).firstMatch.waitForExistence(timeout:5))
        app.buttons.matching(NSPredicate(format:"label CONTAINS %@", "Facecard i perspektywa")).firstMatch.tap()
        let save=app.buttons["Zapisz"].firstMatch
        XCTAssertTrue(save.waitForExistence(timeout:5))
        capture("Czytanie")
        save.tap()
        app.buttons["Zamknij"].firstMatch.tap()
        app.tabBars.buttons["Odkrywaj"].tap()
        capture("Odkrywaj")
        XCTAssertTrue(app.buttons["Zakładki"].waitForExistence(timeout:6))
        app.buttons["Zakładki"].tap()
        app.buttons["Zapisane artykuły"].tap()
        let saved=app.buttons["Zapisane · 1"]
        XCTAssertTrue(saved.waitForExistence(timeout:5))
        saved.tap()
        capture("Biblioteka")
        app.buttons["Usuń z zapisanych"].firstMatch.tap()
        app.tabBars.buttons["Ascend"].tap()
        let node=app.buttons["star-1"]
        XCTAssertTrue(node.waitForExistence(timeout:8))
        capture("Mapa")
        app.buttons["Wszystkie tematy"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Drzewo rozwoju"].waitForExistence(timeout:8))
        capture("Drzewo")
        app.navigationBars.buttons.firstMatch.tap()
        node.tap()
        XCTAssertTrue(app.buttons["Śledź misję"].waitForExistence(timeout:5))
        capture("Misja")
        app.tabBars.buttons["Profil"].tap()
        capture("Profil")
        app.buttons["Podgląd widżetów"].tap()
        XCTAssertTrue(app.navigationBars["Widżety"].waitForExistence(timeout:8))
        capture("Widzety")
        #else
        throw XCTSkip("Wyłącznie osobny, czysty symulator")
        #endif
    }
    @MainActor
    func testEditorial() throws {
        let app=XCUIApplication()
        func shot(_ name:String){
            sleep(1)
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        continueAfterFailure=false
        app.launchArguments=["-DiscoverPreview","-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launch()
        func tap(_ id:String){
            let button=app.buttons[id].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout:8),id)
            button.tap()
        }
        func reveal(_ id:String){
            let button=app.buttons[id].firstMatch
            for _ in 0..<8 {
                if button.exists && button.isHittable {return}
                app.swipeUp(velocity:.slow)
            }
        }
        XCTAssertTrue(app.buttons["Kariera"].waitForExistence(timeout:12))
        sleep(1)
        shot("Discover")
        tap("Kariera")
        shot("Kariera")
        tap("path-sales")
        shot("Sciezka")
        tap("start")
        tap("Zapisz kurs")
        shot("Kurs")
        tap("Spis treści")
        shot("Spis")
        let third=app.buttons.matching(NSPredicate(format:"label BEGINSWITH '3. '")).firstMatch
        XCTAssertTrue(third.waitForExistence(timeout:5))
        third.tap()
        app.swipeUp(velocity:.slow)
        sleep(2)
        shot("Pozycja")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["Kontynuuj naukę"].waitForExistence(timeout:12))
        shot("Kontynuacja")
        tap("course-sales1")
        sleep(2)
        shot("Powrot")
        tap("Spis treści")
        tap("Podsumowanie")
        shot("Wnioski")
        reveal("Dodaj do Dzisiaj")
        tap("Dodaj do Dzisiaj")
        for i in 0..<3 {
            reveal("answer-0")
            tap("answer-0")
            reveal("Sprawdź odpowiedź")
            tap("Sprawdź odpowiedź")
            if i==0 {shot("Quiz")}
            let id=i==2 ? "Zobacz wynik":"Kolejne pytanie"
            reveal(id)
            tap(id)
        }
        reveal("Ukończ kurs")
        tap("Ukończ kurs")
        shot("Wynik")
        reveal("next-course")
        tap("next-course")
        XCTAssertTrue(app.staticTexts["Pierwsze 15 sekund"].firstMatch.waitForExistence(timeout:6))
        shot("Dalej")
        app.terminate()
        app.launch()
        tap("Zakładki")
        shot("Zapisane")
        XCTAssertTrue(app.buttons["course-sales1"].exists)
        app.tabBars.buttons["Dzisiaj"].tap()
        reveal("Usuń z Dzisiaj")
        XCTAssertTrue(app.buttons["Usuń z Dzisiaj"].exists)
        shot("Zadanie")
    }

    @MainActor
    func testCategories() throws {
        let app=XCUIApplication()
        app.launchArguments=["-DiscoverPreview","-AppleLanguages","(pl)"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launch()
        continueAfterFailure=false
        XCTAssertTrue(app.buttons["Kariera"].waitForExistence(timeout:16))
        for name in ["Dla Ciebie","Wygląd","Styl","Kariera","Relacje","Forma"] {
            let category=app.buttons[name].firstMatch
            if !category.isHittable {app.buttons["Kariera"].firstMatch.swipeLeft()}
            category.tap()
            sleep(1)
            XCTAssertTrue(category.isSelected)
            let shot=XCTAttachment(screenshot:app.screenshot())
            shot.name=name
            shot.lifetime = .keepAlways
            add(shot)
        }
    }
}
