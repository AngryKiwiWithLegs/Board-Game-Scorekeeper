import XCTest

/// Plays one short game of each kind through the real interface.
/// Elements are found by identifier, so the flows run in either language.
final class Board_Game_ScorekeeperUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    // MARK: Flows

    @MainActor
    func testWordTilesSurvivesRelaunchAndSettlesLetters() {
        launch(language: "zh-Hans", dark: false)
        shot("home-empty")
        setUp("wordTiles", players: ["小美", "阿杰", "老周"])
        enter(24, allTiles: true)
        tap("mainButton")
        shot("word-keypad")
        tap("pass")
        enter(18)
        expect("score-小美", "74")
        expect("score-阿杰", "0")

        relaunch()
        shot("home-ongoing")
        app.cells.containing(.staticText, identifier: "拼字").firstMatch.tap()
        expect("score-小美", "74")
        enter(11)
        expect("score-小美", "85")
        tap("undo")
        expect("score-小美", "74")
        shot("word-game")

        tap("finish")
        type("6", into: "left-阿杰")
        type("4", into: "left-老周")
        shot("word-letters")
        tap("confirmFinish")
        expect("final-小美", "74")
        expect("final-阿杰", "-6")
        expect("final-老周", "14")
        sleep(3)
        shot("word-result")
    }

    @MainActor
    func testFiveDiceReadsTheDiceAndCanBeCorrected() {
        launch(language: "zh-Hans", dark: true)
        shot("home-dark")
        setUp("fiveDice", players: ["小美", "阿杰", "老周", "Ann", "Bo", "Cy"])
        roll([2, 2, 5, 5, 5])
        shot("dice-offers")
        tap("box-fullHouse")
        expect("score-小美", "25")
        roll([1, 2, 3, 4, 6])
        tap("box-smallStraight")
        expect("score-阿杰", "30")

        tap("score-小美")
        tap("box-fullHouse")
        sleep(1)
        shot("dice-correct")
        tap("value-0")
        expect("score-小美", "0")
        tap("undo")
        expect("score-小美", "25")
        shot("dice-game")
    }

    @MainActor
    func testNumberTilesSettlesEachRoundOnItsOwn() {
        launch(language: "en", dark: false)
        setUp("numberTiles", players: ["Ann", "Bo", "Cy"])
        playRound(winner: "Ann", left: ["Bo": "10", "Cy": "20"])
        expect("score-Ann", "30")
        tap("mainButton")
        tap("out-Ann")
        type("5", into: "left-Bo")
        type("5", into: "left-Cy")
        shot("tiles-round")
        tap("save")
        expect("score-Ann", "40")
        expect("score-Bo", "-15")
        expect("score-Cy", "-25")
        shot("tiles-game")
    }

    @MainActor
    func testCustomLowestWinsWithATie() {
        launch(language: "en", dark: true)
        tap("new-custom")
        let name = app.textFields["gameName"]
        name.tap()
        name.typeText("Mini Golf")
        choose("Lowest score", from: "whoWins")
        shot("custom-setup")
        fillPlayers(["Ann", "Bo", "Cy"])
        tap("mainButton")
        tap("key-3")
        tap("key-sign")
        shot("custom-keypad")
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(1)
        shot("custom-landscape")
        tap("save")
        XCUIDevice.shared.orientation = .portrait
        tap("mainButton")
        tap("key-3")
        tap("key-sign")
        tap("save")
        enter(5)
        expect("score-Ann", "-3")
        shot("custom-game")
        tap("finish")
        app.buttons["Finish Game"].firstMatch.tap()
        expect("winner", "Ann and Bo share first place")
        shot("custom-confetti")
        sleep(3)
        shot("custom-result")
    }

    @MainActor
    func testSettingsSwitchLanguageAndAppearance() {
        launch(language: "zh-Hans", dark: false)
        setUp("numberTiles", players: ["Ann", "Bo"])
        playRound(winner: "Ann", left: ["Bo": "9"])
        goBack(from: "数字牌")

        tap("settings")
        sleep(1)
        shot("settings-zh")
        choose("English", from: "language")
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        choose("Dark", from: "appearance")
        sleep(1)
        shot("settings-en")
        tap("rules")
        XCTAssertTrue(app.navigationBars["Scoring Rules"].waitForExistence(timeout: 5))
        shot("settings-rules")
        goBack(from: "Scoring Rules")
        tap("about")
        expect("version", "1.2")
        sleep(1)
        shot("settings-about")
        goBack(from: "About")
        tap("done")

        // The choice reaches every screen, dialogs included, and outlives a relaunch.
        relaunch()
        XCTAssertTrue(app.navigationBars["Scorekeeper"].waitForExistence(timeout: 5))
        shot("settings-home")
        app.cells.containing(.staticText, identifier: "Number Tiles").firstMatch.tap()
        tap("finish")
        XCTAssertTrue(app.buttons["Finish Game"].firstMatch.waitForExistence(timeout: 5))
        shot("settings-dialog")
        app.buttons["Finish Game"].firstMatch.tap()
        expect("winner", "Ann wins!")
        tap("home")

        tap("settings")
        choose("中文", from: "language")
        XCTAssertTrue(app.navigationBars["设置"].waitForExistence(timeout: 5))
        tap("rules")
        sleep(1)
        shot("settings-rules-zh")
        goBack(from: "计分规则")
        tap("about")
        sleep(1)
        shot("settings-about-zh")
        goBack(from: "关于")
        tap("deleteAll")
        app.alerts.buttons["删除"].tap()
        tap("done")
        XCTAssertFalse(app.cells.containing(.staticText, identifier: "数字牌").staticTexts["Ann 9 · Bo -9"].exists)
    }

    // MARK: Steps

    @MainActor
    private func launch(language: String, dark: Bool) {
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments = ["-resetGames", "-AppleLanguages", "(\(language))"]
        if dark { app.launchArguments += ["-appearance", "dark"] }
        app.launch()
    }

    @MainActor
    private func relaunch() {
        app.terminate()
        app.launchArguments.removeAll { $0 == "-resetGames" }
        app.launch()
    }

    @MainActor
    private func setUp(_ kind: String, players: [String]) {
        tap("new-\(kind)")
        fillPlayers(players)
    }

    @MainActor
    private func fillPlayers(_ names: [String]) {
        for (index, name) in names.enumerated() {
            if index >= 2 { tap("addPlayer") }
            let field = app.textFields["player-\(index)"]
            XCTAssertTrue(field.waitForExistence(timeout: 5))
            field.tap()
            field.typeText(name)
        }
        shot("setup-\(names.count)")
        tap("start")
    }

    @MainActor
    private func enter(_ points: Int, allTiles: Bool = false) {
        tap("mainButton")
        for digit in String(points) { tap("key-\(digit)") }
        if allTiles { app.switches["allTiles"].switches.firstMatch.tap() }
        tap("save")
    }

    /// Names the bar, because on iPad the one behind an open sheet can be found too.
    @MainActor
    private func goBack(from title: String) {
        app.navigationBars[title].buttons.firstMatch.tap()
    }

    @MainActor
    private func roll(_ dice: [Int]) {
        for face in dice { tap("die-\(face)") }
    }

    @MainActor
    private func playRound(winner: String, left: [String: String]) {
        tap("mainButton")
        tap("out-\(winner)")
        for (name, value) in left { type(value, into: "left-\(name)") }
        tap("save")
    }

    @MainActor
    private func type(_ text: String, into identifier: String) {
        let field = app.textFields[identifier]
        XCTAssertTrue(field.waitForExistence(timeout: 5), identifier)
        field.tap()
        field.typeText(text)
    }

    @MainActor
    private func tap(_ identifier: String) {
        let button = app.buttons[identifier].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), identifier)
        button.tap()
    }

    /// Opens a menu row and waits for the menu before picking from it.
    @MainActor
    private func choose(_ option: String, from menu: String) {
        tap(menu)
        let item = app.buttons[option].firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: 10), "\(option) in \(menu)")
        item.tap()
    }

    /// The element's label holds this exact word, such as "Ann, Next, 30" holding "30".
    /// The wait outlasts the confetti: labels can't be read reliably while it is falling.
    @MainActor
    private func expect(_ identifier: String, _ text: String, line: UInt = #line) {
        let element = app.descendants(matching: .any)[identifier].firstMatch
        let pattern = "(?s)(.*[^0-9-])?\(NSRegularExpression.escapedPattern(for: text))([^0-9].*)?"
        let matches = NSPredicate(format: "label MATCHES %@", pattern)
        let wait = XCTNSPredicateExpectation(predicate: matches, object: element)
        // Returns as soon as the text matches; a CI iPad needs long to answer while confetti is drawn.
        let result = XCTWaiter().wait(for: [wait], timeout: 60)
        XCTAssertEqual(result, .completed, "\(identifier) is \"\(element.label)\", not \(text)", line: line)
    }

    @MainActor
    private func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot(), quality: .medium)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
