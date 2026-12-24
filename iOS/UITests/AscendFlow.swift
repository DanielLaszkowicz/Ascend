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
        _ = app.staticTexts["position"].firstMatch.waitForExistence(timeout:4)
        app.swipeLeft()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format:"label BEGINSWITH %@", "2 / ")).firstMatch.waitForExistence(timeout:5))
        app.buttons["Poprzednia karta"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format:"label BEGINSWITH %@", "1 / ")).firstMatch.waitForExistence(timeout:5))
        app.buttons["Zakładki"].tap()
        let saved=app.buttons["Zapisane · 1"]
        XCTAssertTrue(saved.waitForExistence(timeout:5))
        saved.tap()
        capture("Biblioteka")
        app.buttons["Usuń z zapisanych"].firstMatch.tap()
        app.buttons["Zamknij"].firstMatch.tap()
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
            let image=XCTAttachment(screenshot:app.screenshot())
            image.name=name;image.lifetime = .keepAlways;add(image)
        }
        app.launch()
        app.tabBars.buttons["Odkrywaj"].tap()
        XCTAssertTrue(app.buttons["Czytaj"].firstMatch.waitForExistence(timeout:8))
        shot("Portret")
        app.swipeLeft()
        sleep(1)
        shot("Styl")
        app.swipeLeft()
        sleep(1)
        shot("Kariera")
        app.buttons["Forma"].firstMatch.tap()
        sleep(1)
        shot("Forma")
        app.terminate()
        app.launchArguments=["-IllustrationGallery"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Illustration Gallery"].waitForExistence(timeout:8))
        shot("Galeria")
        app.swipeUp()
        app.swipeUp()
        app.swipeDown()
    }
}
