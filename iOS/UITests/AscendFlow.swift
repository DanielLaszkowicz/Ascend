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
        XCTAssertEqual(first.label,"Cofnij wykonanie")
        app.terminate()
        app.launch()
        XCTAssertTrue(first.waitForExistence(timeout:15))
        XCTAssertEqual(first.label,"Cofnij wykonanie")
        first.tap()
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
        app.tabBars.buttons["Dzisiaj"].tap()
        XCTAssertTrue(app.buttons["focus-action"].waitForExistence(timeout:12))
        shot("Kontynuacja")
        reveal("course-sales1");tap("course-sales1")
        sleep(2)
        shot("Powrot")
        tap("Spis treści")
        tap("Podsumowanie")
        shot("Wnioski")
        if app.buttons["Oznacz jako przeczytane"].exists {tap("Oznacz jako przeczytane")}
        shot("Praktyka")
        reveal("Dodaj do Dzisiaj")
        tap("Dodaj do Dzisiaj")
        shot("Planowanie")
        tap("save-task")
        XCTAssertTrue(app.buttons["planned-sales1"].waitForExistence(timeout:8))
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
        reveal("check-practice-sales1")
        tap("check-practice-sales1")
        shot("Zadanie")
        app.tabBars.buttons["Odkrywaj"].tap()
        tap("course-sales1")
        tap("Spis treści")
        tap("Podsumowanie")
        reveal("Cofnij wykonanie ćwiczenia")
        tap("Cofnij wykonanie ćwiczenia")
        XCTAssertTrue(app.buttons["Oznacz jako wykonane"].exists)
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

    @MainActor
    func testToday() throws {
        let app=XCUIApplication()
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launch()
        continueAfterFailure=false
        func tap(_ name:String){
            let b=app.buttons[name].firstMatch
            XCTAssertTrue(b.waitForExistence(timeout:12),name)
            b.tap()
        }
        func shot(_ name:String){
            sleep(1)
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        XCTAssertTrue(app.buttons["Dodaj zadanie"].waitForExistence(timeout:20))
        shot("Today")
        tap("Dodaj zadanie")
        let title=app.textFields["task-title"].firstMatch
        if title.exists {title.tap();title.typeText("Plan rozmowy")}
        else {app.textViews.firstMatch.tap();app.textViews.firstMatch.typeText("Plan rozmowy")}
        tap("save-task")
        shot("Manual")
        tap("Ile masz teraz czasu?")
        shot("Czas")
        tap("Zamknij")
        tap("day-options")
        tap("Dostosuj dzień")
        shot("Tryby")
        tap("Lekki")
        tap("Zamknij")
        shot("Lekki")
        tap("day-options")
        tap("Podsumowanie")
        shot("Refleksja")
        tap("Zapisz refleksję")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["focus-action"].waitForExistence(timeout:16))
        XCTAssertTrue(app.buttons["focus-action"].label.contains("Plan rozmowy"))
    }

    @MainActor
    func testRoutineDay() throws {
        let app=XCUIApplication()
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Morning"
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        continueAfterFailure=false
        let date=DateFormatter()
        date.locale=Locale(identifier:"en_US_POSIX")
        date.dateFormat="yyyy-MM-dd"
        let today=date.string(from:Date())
        let tomorrow=date.string(from:Calendar.current.date(byAdding:.day,value:1,to:Date())!)
        let check="check-warmup@"+today
        func tap(_ id:String){
            let button=app.buttons[id].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout:12),id)
            button.tap()
        }
        app.launch()
        tap(check)
        XCTAssertEqual(app.buttons[check].firstMatch.label,"Cofnij wykonanie")
        tap(check)
        tap("edit-warmup@"+today)
        tap("Jutro")
        tap("save-task")
        sleep(1)
        XCTAssertFalse(app.buttons[check].exists)
        app.terminate()
        app.launch()
        tap("day-"+tomorrow)
        XCTAssertTrue(app.buttons[check].waitForExistence(timeout:6))
        XCTAssertTrue(app.buttons["check-warmup@"+tomorrow].exists)
        let shot=XCTAttachment(screenshot:app.screenshot())
        shot.name="Przelozenie";shot.lifetime = .keepAlways;add(shot)
    }
    @MainActor
    func testPolish() throws {
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Empty"
        app.launch()
        func tap(_ id:String){
            let button=app.buttons[id].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout:10),id)
            button.tap()
        }
        func shot(_ name:String){
            sleep(1)
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        tap("Biblioteka")
        XCTAssertTrue(app.navigationBars["Krótkie lekcje"].waitForExistence(timeout:8))
        shot("Biblioteka")
        app.navigationBars.buttons.firstMatch.tap()
        let insight=app.buttons.matching(NSPredicate(format:"identifier BEGINSWITH 'insight-'")).firstMatch
        XCTAssertTrue(insight.waitForExistence(timeout:8))
        insight.tap()
        tap("Zapisz")
        tap("Usuń z zapisanych")
        let read=app.buttons["Oznacz jako przeczytane"]
        for _ in 0..<8 {
            if read.exists && read.isHittable {break}
            app.swipeUp()
        }
        tap("Oznacz jako przeczytane")
        tap("Zamknij")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format:"label CONTAINS 'Przeczytano'")).firstMatch.waitForExistence(timeout:6))
        shot("Odczyt")
        app.terminate()
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Suggested"
        app.launch()
        tap("Dodaj do planu")
        XCTAssertTrue(app.buttons["edit-learn-read-style1"].waitForExistence(timeout:8))
        XCTAssertFalse(app.buttons["Dodaj do planu"].exists)
        shot("Dodany")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["edit-learn-read-style1"].waitForExistence(timeout:8))
    }

    @MainActor
    func testReadStatus() throws {
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Read"
        app.launchArguments=["-DiscoverPreview","-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        func tap(_ id:String){
            let b=app.buttons[id].firstMatch
            XCTAssertTrue(b.waitForExistence(timeout:10),id)
            b.tap()
        }
        func shot(_ name:String){
            sleep(1)
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        app.launch()
        let tile=app.buttons["course-style1"].firstMatch
        XCTAssertTrue(tile.waitForExistence(timeout:12))
        XCTAssertTrue(tile.label.contains("Przeczytano"))
        tap("course-style1")
        XCTAssertTrue(app.buttons["Dodaj do Dzisiaj"].waitForExistence(timeout:10))
        shot("Koszula")
        tap("Spis treści")
        app.buttons.matching(NSPredicate(format:"label BEGINSWITH '1. '")).firstMatch.tap()
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(tile.waitForExistence(timeout:8))
        XCTAssertTrue(tile.label.contains("Przeczytano"))
        XCTAssertFalse(tile.label.contains("Rozdział 1"))
        shot("PoCofnieciu")
        app.terminate()
        app.launch()
        XCTAssertTrue(tile.waitForExistence(timeout:12))
        XCTAssertTrue(tile.label.contains("Przeczytano"))
        tap("Kariera")
        tap("path-sales")
        shot("Sciezka")
        app.swipeUp(velocity:.fast)
        app.swipeUp(velocity:.fast)
        shot("KoniecSciezki")
    }
}
