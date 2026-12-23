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
}
