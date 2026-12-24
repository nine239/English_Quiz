//
//  ReviewSchedulerTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import XCTest
@testable import English_Quiz

final class ReviewSchedulerTests: XCTestCase {

    func testCorrectAnswerMovesUpOneBoxWithMaximumFive() throws {
        let cases = [
            (currentBox: 1, expectedBox: 2),
            (currentBox: 2, expectedBox: 3),
            (currentBox: 3, expectedBox: 4),
            (currentBox: 4, expectedBox: 5),
            (currentBox: 5, expectedBox: 5)
        ]

        for testCase in cases {
            let progress = try WordProgress(
                wordID: "w001",
                box: testCase.currentBox
            )

            let result = ReviewScheduler.nextBox(
                for: progress,
                isCorrect: true
            )

            XCTAssertEqual(
                result,
                testCase.expectedBox,
                "Sai khi trả lời đúng ở hộp \(testCase.currentBox)"
            )
        }
    }

    func testWrongAnswerAlwaysReturnsToBoxOne() throws {
        for currentBox in 1...5 {
            let progress = try WordProgress(
                wordID: "w001",
                box: currentBox
            )

            let result = ReviewScheduler.nextBox(
                for: progress,
                isCorrect: false
            )

            XCTAssertEqual(
                result,
                1,
                "Sai khi trả lời sai ở hộp \(currentBox)"
            )
        }
    }
    
    func testCorrectAnswerSchedulesUsingNewBox() throws {
        let today = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        let cases = [
            (
                currentBox: 1,
                expectedBox: 2,
                expectedDate: try LocalDate(
                    year: 2026, month: 12, day: 22
                )
            ),
            (
                currentBox: 2,
                expectedBox: 3,
                expectedDate: try LocalDate(
                    year: 2026, month: 12, day: 24
                )
            ),
            (
                currentBox: 3,
                expectedBox: 4,
                expectedDate: try LocalDate(
                    year: 2026, month: 12, day: 27
                )
            ),
            (
                currentBox: 4,
                expectedBox: 5,
                expectedDate: try LocalDate(
                    year: 2027, month: 1, day: 3
                )
            ),
            (
                currentBox: 5,
                expectedBox: 5,
                expectedDate: try LocalDate(
                    year: 2027, month: 1, day: 3
                )
            )
        ]

        for testCase in cases {
            let progress = try WordProgress(
                wordID: "w001",
                box: testCase.currentBox
            )

            let result = try ReviewScheduler.applyAnswer(
                to: progress,
                isCorrect: true,
                today: today
            )

            XCTAssertEqual(result.wordID, "w001")
            XCTAssertEqual(result.box, testCase.expectedBox)

            XCTAssertEqual(
                result.nextDueDate,
                testCase.expectedDate,
                "Sai hạn ôn khi trả lời đúng từ hộp \(testCase.currentBox)"
            )
        }
    }
    
    func testWrongAnswerSchedulesTomorrowFromEveryBox() throws {
        let today = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        let tomorrow = try LocalDate(
            year: 2026,
            month: 12,
            day: 21
        )

        for box in 1...5 {
            let progress = try WordProgress(
                wordID: "w001",
                box: box
            )

            let result = try ReviewScheduler.applyAnswer(
                to: progress,
                isCorrect: false,
                today: today
            )

            XCTAssertEqual(result.wordID, "w001")
            XCTAssertEqual(result.box, 1)
            XCTAssertEqual(result.nextDueDate, tomorrow)
        }
    }
    
    func testOverdueWordIsScheduledFromAnswerDate() throws {
        let oldDueDate = try LocalDate(
            year: 2026,
            month: 12,
            day: 1
        )

        let progress = try WordProgress(
            wordID: "w001",
            box: 2,
            nextDueDate: oldDueDate
        )

        let today = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        let result = try ReviewScheduler.applyAnswer(
            to: progress,
            isCorrect: true,
            today: today
        )

        XCTAssertEqual(result.box, 3)

        XCTAssertEqual(
            result.nextDueDate,
            try LocalDate(year: 2026, month: 12, day: 24)
        )

        // Giá trị tiến độ ban đầu không bị thay đổi.
        XCTAssertEqual(progress.box, 2)
        XCTAssertEqual(progress.nextDueDate, oldDueDate)
    }
    
    func testWrongAnswerRemovesLearnedStatus() throws {
        let today = try LocalDate(
            year: 2026,
            month: 12,
            day: 20
        )

        let progress = try WordProgress(
            wordID: "w001",
            box: 4,
            nextDueDate: today
        )

        XCTAssertTrue(progress.isLearned)

        let result = try ReviewScheduler.applyAnswer(
            to: progress,
            isCorrect: false,
            today: today
        )

        XCTAssertEqual(result.box, 1)
        XCTAssertFalse(result.isLearned)
    }
}
