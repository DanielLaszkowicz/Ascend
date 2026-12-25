import XCTest

final class AscendFlow: XCTestCase {
    @MainActor
    func testFreshSimulator() throws {
        #if targetEnvironment(simulator)
        let app=XCUIApplication()
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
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
        // The completed group can be under the floating tab bar.
        if first.frame.maxY >= app.tabBars.firstMatch.frame.minY || !first.isHittable {
            let from=app.coordinate(withNormalizedOffset:CGVector(dx:0.72,dy:0.71))
            from.press(forDuration:0.05,thenDragTo:app.coordinate(withNormalizedOffset:CGVector(dx:0.72,dy:0.40)),withVelocity:.slow,thenHoldForDuration:0.2)
        }
        XCTAssertTrue(first.isHittable)
        first.tap()
        XCTAssertEqual(first.label,"Zalicz krok")
        app.tabBars.buttons["Ascend"].tap()
        let node=app.buttons["star-1"]
        XCTAssertTrue(app.buttons["node-career"].waitForExistence(timeout:8))
        let camera=app.buttons["node-career"].frame
        capture("Mapa")
        app.buttons["atlas-layers"].tap()
        let topics=app.buttons["Wszystkie tematy"].firstMatch
        XCTAssertTrue(app.navigationBars["Warstwy"].waitForExistence(timeout:8))
        for _ in 0..<3 {
            if topics.exists && topics.isHittable {break}
            app.swipeUp(velocity:.slow)
        }
        XCTAssertTrue(topics.exists && topics.isHittable)
        topics.tap()
        XCTAssertTrue(app.navigationBars["Drzewo rozwoju"].waitForExistence(timeout:8))
        capture("Drzewo")
        XCTAssertTrue(node.waitForExistence(timeout:8))
        node.tap()
        XCTAssertTrue(app.buttons["Śledź misję"].waitForExistence(timeout:5))
        XCTAssertTrue(app.navigationBars["Tydzień 1"].exists)
        XCTAssertTrue(app.staticTexts["Kadry bazowe"].exists)
        capture("Misja")
        let progress=app.staticTexts["topic-progress-1"].label
        XCTAssertTrue(progress.contains("0 z 3"),progress)
        app.buttons["Śledź misję"].tap()
        XCTAssertTrue(app.buttons["Przestań śledzić"].waitForExistence(timeout:5))
        app.buttons["Przestań śledzić"].tap()
        XCTAssertTrue(app.buttons["Śledź misję"].waitForExistence(timeout:5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Drzewo rozwoju"].waitForExistence(timeout:5))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Wszystkie tematy"].firstMatch.waitForExistence(timeout:5))
        capture("Warstwy po powrocie")
        app.buttons["atlas-close"].tap()
        XCTAssertTrue(app.buttons["node-career"].waitForExistence(timeout:8))
        XCTAssertEqual(app.buttons["node-career"].frame,camera)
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

extension AscendFlow {
    @MainActor func testAtlas() throws {
        #if targetEnvironment(simulator)
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Empty"
        app.launch()
        func shot(_ name:String){
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        func tap(_ key:String){
            let button=app.buttons[key].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout:8),key)
            button.tap()
        }
        XCTAssertTrue(app.tabBars.buttons["Ascend"].waitForExistence(timeout:15))
        print("ATLAS_RECORD_START")
        sleep(2)
        app.tabBars.buttons["Ascend"].tap()
        sleep(1)
        shot("Overview")
        tap("node-career")
        sleep(2)
        shot("Career")
        let p=app.coordinate(withNormalizedOffset:CGVector(dx:0.51,dy:0.45))
        p.press(forDuration:0.12,thenDragTo:p.withOffset(CGVector(dx:24,dy:-38)),withVelocity:.slow,thenHoldForDuration:0.18)
        sleep(1)
        tap("node-price")
        sleep(2)
        shot("Price")
        print("ATLAS_DRAW_MS",app.buttons["node-price"].value as? String ?? "")
        tap("atlas-open")
        sleep(1)
        shot("Detail")
        tap("atlas-learn")
        XCTAssertTrue(app.buttons["Spis treści"].waitForExistence(timeout:10))
        shot("Course")
        tap("Spis treści")
        let third=app.buttons.matching(NSPredicate(format:"label BEGINSWITH '3. '")).firstMatch
        XCTAssertTrue(third.waitForExistence(timeout:5))
        third.tap()
        sleep(1)
        app.navigationBars.buttons.firstMatch.tap()
        tap("atlas-close")
        sleep(1)
        let before=app.buttons["node-price"].frame
        app.tabBars.buttons["Odkrywaj"].tap()
        let current=app.buttons["course-sales7"].firstMatch
        XCTAssertTrue(current.waitForExistence(timeout:6))
        XCTAssertTrue(current.label.contains("Rozdział 3"),current.label)
        app.tabBars.buttons["Ascend"].tap()
        XCTAssertTrue(app.buttons["node-price"].waitForExistence(timeout:5))
        XCTAssertEqual(app.buttons["node-price"].frame,before)
        shot("Return")
        tap("atlas-center")
        sleep(2)
        shot("ZoomOut")
        print("ATLAS_RECORD_END")
        tap("atlas-search")
        let field=app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout:6))
        field.tap();field.typeText("sprzedaz")
        shot("Search")
        tap("find-sales")
        sleep(1)
        tap("atlas-layers")
        sleep(1)
        shot("Layers")
        tap("atlas-close")
        tap("atlas-search")
        app.searchFields.firstMatch.tap();app.searchFields.firstMatch.typeText("cenowe")
        tap("find-price")
        sleep(2)
        tap("atlas-open")
        for _ in 0..<4 {
            if app.buttons["plan-sales7"].isHittable {break}
            app.swipeUp(velocity:.slow)
        }
        tap("plan-sales7")
        tap("save-task")
        tap("atlas-close")
        app.tabBars.buttons["Dzisiaj"].tap()
        sleep(1)
        XCTAssertTrue(app.buttons["check-practice-sales7"].waitForExistence(timeout:8))
        shot("Plan")
        tap("check-practice-sales7")
        tap("edit-practice-sales7")
        tap("task-map")
        XCTAssertTrue(app.buttons["node-price"].waitForExistence(timeout:8))
        app.terminate()
        app.launch()
        app.tabBars.buttons["Ascend"].tap()
        XCTAssertTrue(app.buttons["node-price"].waitForExistence(timeout:8))
        XCTAssertTrue(app.buttons["atlas-open"].label.contains("Obiekcje cenowe"))
    #else
        throw XCTSkip("Tylko izolowany profil symulatora")
    #endif
    }

    @MainActor func testPinchOnAtlas() throws {
        #if targetEnvironment(simulator)
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchArguments=["-AtlasPreview","-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Empty"
        app.launchEnvironment["ATLAS_ZOOM"]="1"
        app.launch()
        let price=app.buttons["node-price"]
        XCTAssertTrue(price.waitForExistence(timeout:12))
        // Pinch inside the canvas, away from the tab bar and context panel.
        price.pinch(withScale:0.53,velocity:-1.1)
        sleep(1)
        let image=XCTAttachment(screenshot:app.screenshot())
        image.name="Pinch";image.lifetime = .keepAlways;add(image)
        XCTAssertTrue(app.buttons["node-communication"].waitForExistence(timeout:5))
        app.buttons["atlas-center"].tap()
        sleep(1)
        XCTAssertTrue(app.buttons["node-sales"].waitForExistence(timeout:5))
        #else
        throw XCTSkip("Tylko izolowany profil symulatora")
        #endif
    }
}

#if targetEnvironment(simulator)
extension AscendFlow {
    @MainActor func testAtlasPolish() throws {
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Empty"
        app.launch()
        func shot(_ name:String){
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        func tap(_ key:String){
            let button=app.buttons[key].firstMatch
            XCTAssertTrue(button.exists || button.waitForExistence(timeout:8),key)
            button.tap()
            usleep(650000)
        }
        func node(_ id:String,_ name:String) {
            tap("node-"+id)
            let panel=app.buttons.matching(identifier:"atlas-open")
                .matching(NSPredicate(format:"label CONTAINS %@",name)).firstMatch
            XCTAssertTrue(panel.exists || panel.waitForExistence(timeout:6),id)
        }
        func tab(_ key:String) {
            app.tabBars.buttons[key].tap()
            usleep(550000)
        }
        func home(){
            tap("atlas-center")
            if app.buttons["atlas-open"].exists {tap("atlas-center")}
            XCTAssertTrue(app.buttons["node-career"].exists || app.buttons["node-career"].waitForExistence(timeout:4))
            XCTAssertFalse(app.buttons["atlas-open"].exists)
        }
        XCTAssertTrue(app.tabBars.buttons["Ascend"].waitForExistence(timeout:15))
        print("MEASURE_BASELINE")
        sleep(5)
        print("ATLAS_RECORD_START")
        sleep(1)
        tab("Ascend")
        shot("Overview")
        node("career","Kariera")
        shot("Career")
        node("price","Obiekcje cenowe")
        shot("Focus")
        print("ATLAS_DRAW_MS",app.buttons["node-price"].value as? String ?? "")
        home()
        shot("ReturnOverview")
        node("fitness","Forma")
        shot("Fitness")
        node("recovery","Regeneracja")
        node("rest","Odpoczynek")
        shot("Recovery")
        XCTAssertFalse(app.buttons["atlas-open"].label.contains("0/0"))
        app.buttons["node-rest"].pinch(withScale:0.66,velocity:-1.6)
        usleep(450000)
        shot("Intermediate")
        XCTAssertGreaterThan(app.buttons.matching(NSPredicate(format:"identifier BEGINSWITH 'node-'")).count,1)
        let p=app.coordinate(withNormalizedOffset:CGVector(dx:0.48,dy:0.45))
        p.press(forDuration:0.07,thenDragTo:p.withOffset(CGVector(dx:61,dy:-52)),withVelocity:.fast,thenHoldForDuration:0.05)
        tab("Dzisiaj")
        print("ATLAS_RECORD_END")
        tab("Ascend")
        home()
        node("career","Kariera")
        XCTAssertFalse(app.buttons["node-rest"].exists)
        home()
        node("fitness","Forma")
        node("training","Trening")
        node("plan","Plan treningu")
        tap("atlas-open")
        XCTAssertTrue(app.staticTexts["Plan treningu"].waitForExistence(timeout:6))
        tap("atlas-close")
        app.buttons["node-plan"].pinch(withScale:0.53,velocity:-1.1)
        sleep(1)
        node("recovery","Regeneracja")
        node("rest","Odpoczynek")
        tap("atlas-open")
        XCTAssertTrue(app.staticTexts["Odpoczynek"].waitForExistence(timeout:6))
        tap("atlas-close")
        home()
        node("style","Styl")
        shot("Style")
        node("basics","Fundamenty")
        node("ratio","Proporcje")
        app.buttons["node-ratio"].pinch(withScale:0.53,velocity:-1.1)
        sleep(1)
        node("closet","Garderoba")
        home()
        node("look","Wygląd")
        shot("Appearance")
        home()
        node("social","Relacje")
        shot("Relationships")
        home()
        print("MEASURE_GESTURES")
        for _ in 0..<10 {
            for scale:CGFloat in [1.55,0.55] {
                let career=app.buttons["node-career"]
                XCTAssertTrue(career.isHittable)
                XCTAssertTrue(career.frame.midX.isFinite && career.frame.midY.isFinite)
                career.pinch(withScale:scale,velocity:scale>1 ? 1.8 : -1.6)
                usleep(220000)
            }
        }
        home()
        for key in ["look","style","career","fitness","social"] {
            tap("node-"+key)
            home()
        }
        print("MEASURE_IDLE")
        sleep(20)
        tab("Dzisiaj")
        print("MEASURE_HIDDEN")
        sleep(6)
        for _ in 0..<2 {
            for key in ["Ascend","Odkrywaj","Ascend","Profil","Ascend","Dzisiaj"] {tab(key)}
        }
        tab("Ascend")
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["node-career"].waitForExistence(timeout:6))
    }

    // XCUIApplication.open launches a new process and cannot exercise a live draft.
    @MainActor private func openSystemLink(_ route:String) {
        XCUIDevice.shared.system.open(URL(string:"ascend://"+route)!)
        let springboard=XCUIApplication(bundleIdentifier:"com.apple.springboard")
        let confirm=springboard.alerts.buttons.matching(NSPredicate(format:"label IN %@",["Open","Otwórz"])).firstMatch
        if confirm.waitForExistence(timeout:2) { confirm.tap() }
    }

    @MainActor
    func testExternalRoutesAndDraft() throws {
        continueAfterFailure=false
        let app=XCUIApplication()
        let session=UUID().uuidString
        app.launchEnvironment["ASCEND_TEST_SESSION"]=session
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        app.launch()
        func open(_ route:String) { openSystemLink(route) }
        func tap(_ id:String){
            let button=app.buttons[id].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout:10),id)
            button.tap()
        }
        tap("Dodaj zadanie")
        let title=app.textFields["task-title"].exists ? app.textFields["task-title"].firstMatch : app.textViews.firstMatch
        XCTAssertTrue(title.wait(for:\.isHittable,toEqual:true,timeout:8))
        title.tap()
        if !app.keyboards.firstMatch.waitForExistence(timeout:3) {title.tap()}
        title.typeText("Plan QA")
        open("topic/1")
        open("course/sales3")
        tap("Anuluj")
        tap("Wróć do edycji")
        XCTAssertEqual(title.value as? String,"Plan QA")
        tap("save-task")
        XCTAssertTrue(app.staticTexts["reader-sales3"].waitForExistence(timeout:12))
        open("topic/1")
        XCTAssertTrue(app.buttons["Śledź misję"].waitForExistence(timeout:10))
        open("topic/1")
        XCTAssertTrue(app.navigationBars["Tydzień 1"].waitForExistence(timeout:8))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["atlas-layers"].waitForExistence(timeout:8))
        open("today")
        XCTAssertTrue(app.buttons["Dodaj zadanie"].waitForExistence(timeout:10))
        open("topic/xyz")
        XCTAssertTrue(app.staticTexts["Nieprawidłowy adres. Sprawdź link."].waitForExistence(timeout:8))
        tap("OK")
        open("practice/practice-absent")
        XCTAssertTrue(app.staticTexts["Nie znaleziono tematu lub ćwiczenia."].waitForExistence(timeout:8))
        tap("OK")
    }

    @MainActor
    func testUnreadableJournal() {
        let app=XCUIApplication()
        let session=UUID().uuidString
        app.launchEnvironment["ASCEND_TEST_SESSION"]=session
        app.launchArguments=["-AppleLanguages","(pl)","-ascend.learning.v1."+session,"broken"]
        app.launch()
        continueAfterFailure=false
        XCTAssertTrue(app.staticTexts["journal-warning"].firstMatch.waitForExistence(timeout:15))
        app.buttons["Dodaj zadanie"].tap()
        let field=app.textFields["task-title"].exists ? app.textFields["task-title"].firstMatch : app.textViews.firstMatch
        field.tap()
        field.typeText("Szkic")
        app.buttons["save-task"].tap()
        XCTAssertTrue(app.buttons["save-task"].exists)
        XCTAssertEqual(field.value as? String,"Szkic")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["journal-warning"].firstMatch.waitForExistence(timeout:15))
    }

    @MainActor
    func testColdRoutes() throws {
        let app=XCUIApplication()
        continueAfterFailure=false
        app.launchEnvironment["ASCEND_TEST_SESSION"]=UUID().uuidString
        app.launchEnvironment["ASCEND_DAY_PREVIEW"]="Read"
        app.launchArguments=["-AppleLanguages","(pl)","-AppleLocale","pl_PL"]
        func cold(_ route:String) {
            if app.state != .notRunning {app.terminate()}
            app.open(URL(string:"ascend://"+route)!)
        }
        cold("course/style1")
        let add=app.buttons["Dodaj do Dzisiaj"].firstMatch
        XCTAssertTrue(add.waitForExistence(timeout:12))
        add.tap()
        app.buttons["Jutro"].tap()
        app.buttons["save-task"].tap()
        XCTAssertTrue(app.buttons["planned-style1"].waitForExistence(timeout:8))
        cold("practice/practice-style1")
        XCTAssertTrue(app.navigationBars["Szczegóły"].waitForExistence(timeout:12))
        // The tab behind the sheet also has the label Dzisiaj.
        let dates=app.buttons.matching(identifier:"Dzisiaj").allElementsBoundByIndex
        try XCTUnwrap(dates.first(where:{$0.isHittable})).tap()
        app.buttons["save-task"].tap()
        XCTAssertTrue(app.navigationBars["Szczegóły"].waitForNonExistence(timeout:8))
        cold("today")
        let row=app.buttons["check-practice-style1"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout:12))
        XCTAssertEqual(row.label,"Zalicz krok")
        row.tap()
        XCTAssertEqual(row.label,"Cofnij wykonanie")
        cold("topic/1")
        XCTAssertTrue(app.staticTexts["Kadry bazowe"].waitForExistence(timeout:12))
        openSystemLink("today")
        XCTAssertTrue(row.waitForExistence(timeout:12))
        XCTAssertEqual(row.label,"Cofnij wykonanie")
    }

    @MainActor
    func testPracticeLinkAfterMove() {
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
        app.launch()
        tap("course-style1")
        tap("Dodaj do Dzisiaj")
        tap("Jutro")
        tap("save-task")
        XCTAssertTrue(app.buttons["planned-style1"].waitForExistence(timeout:8))
        XCUIDevice.shared.press(.home)
        openSystemLink("practice/practice-style1")
        XCTAssertTrue(app.navigationBars["Szczegóły"].waitForExistence(timeout:10))
        tap("Anuluj")
        XCTAssertTrue(app.buttons["edit-practice-style1"].waitForExistence(timeout:8))
        openSystemLink("today")
        XCTAssertTrue(app.buttons["Dodaj zadanie"].waitForExistence(timeout:8))
        XCTAssertTrue(app.buttons["edit-practice-style1"].waitForNonExistence(timeout:6))
    }
}
#endif
