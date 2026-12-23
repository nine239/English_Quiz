//
//  WordProgressTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class WordProgressTests: XCTestCase {

    func testNewWordStartsInBoxOneWithoutDueDate() throws {
        let progress = try WordProgress(wordID: "w001")

        XCTAssertEqual(progress.wordID, "w001")
        XCTAssertEqual(progress.box, 1)
        XCTAssertNil(progress.nextDueDate)
        XCTAssertFalse(progress.isLearned)
    }

    func testAcceptsEveryValidBox() throws {
        let dueDate = try LocalDate(
            year: 2026,
            month: 12,
            day: 27
        )

        for box in 1...5 {
            let progress = try WordProgress(
                wordID: "w001",
                box: box,
                nextDueDate: dueDate
            )

            XCTAssertEqual(progress.box, box)
            XCTAssertEqual(progress.nextDueDate, dueDate)
        }
    }

    func testRejectsBoxesOutsideAllowedRange() {
        for box in [-1, 0, 6] {
            XCTAssertThrowsError(
                try WordProgress(
                    wordID: "w001",
                    box: box
                )
            )
        }
    }

    func testRejectsEmptyWordID() {
        for wordID in ["", "   ", "\t\n"] {
            XCTAssertThrowsError(
                try WordProgress(wordID: wordID)
            )
        }
    }

    func testOnlyBoxesFourAndFiveCountAsLearned() throws {
        let dueDate = try LocalDate(
            year: 2026,
            month: 12,
            day: 27
        )

        for box in 1...5 {
            let progress = try WordProgress(
                wordID: "w001",
                box: box,
                nextDueDate: dueDate
            )

            let expected = [4, 5].contains(box)

            XCTAssertEqual(
                progress.isLearned,
                expected,
                "Sai trạng thái đã học ở hộp \(box)"
            )
        }
    }

    func testEncodesAndDecodesProgress() throws {
        let dueDate = try LocalDate(
            year: 2026,
            month: 12,
            day: 27
        )

        let original = try WordProgress(
            wordID: "w001",
            box: 4,
            nextDueDate: dueDate
        )

        let data = try JSONEncoder().encode(original)

        let decoded = try JSONDecoder().decode(
            WordProgress.self,
            from: data
        )

        XCTAssertEqual(decoded, original)
    }

    func testEncodesAndDecodesNewWordProgress() throws {
        let original = try WordProgress(wordID: "w001")

        let data = try JSONEncoder().encode(original)

        let decoded = try JSONDecoder().decode(
            WordProgress.self,
            from: data
        )

        XCTAssertEqual(decoded, original)
        XCTAssertNil(decoded.nextDueDate)
    }

    func testRejectsInvalidBoxWhenDecoding() {
        let json = """
        {
            "wordID": "w001",
            "box": 6
        }
        """

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                WordProgress.self,
                from: Data(json.utf8)
            )
        )
    }

    func testRejectsEmptyWordIDWhenDecoding() {
        let json = """
        {
            "wordID": "",
            "box": 1
        }
        """

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                WordProgress.self,
                from: Data(json.utf8)
            )
        )
    }
}
