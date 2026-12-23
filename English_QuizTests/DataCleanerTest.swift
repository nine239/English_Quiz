//
//  DataCleanerTest.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class DataCleanerTests: XCTestCase {

    private func cleanTopics(
        json: String
    ) throws -> TopicCleanResult {
        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: Data(json.utf8)
        )

        return DataCleaner.cleanTopics(from: payload)
    }

    func testNormalizesTopicsAndPreservesOrder() throws {
        let result = try cleanTopics(
            json: """
            {
                "topics": [
                    {"id": " school ", "name": "  School  "},
                    {"id": "sports", "name": "Sports"}
                ],
                "words": []
            }
            """
        )

        XCTAssertEqual(
            result.topics,
            [
                Topic(id: "school", name: "School"),
                Topic(id: "sports", name: "Sports")
            ]
        )

        XCTAssertTrue(result.issues.isEmpty)
    }

    func testRejectsInvalidTopicFields() throws {
        let result = try cleanTopics(
            json: """
            {
                "topics": [
                    {"name": "School"},
                    {"id": "food", "name": null},
                    {"id": "travel", "name": "   "}
                ],
                "words": []
            }
            """
        )

        XCTAssertTrue(result.topics.isEmpty)

        XCTAssertEqual(
            result.issues,
            [
                TopicCleaningIssue(
                    sourceIndex: 0,
                    reason: .invalidID
                ),
                TopicCleaningIssue(
                    sourceIndex: 1,
                    reason: .invalidName
                ),
                TopicCleaningIssue(
                    sourceIndex: 2,
                    reason: .invalidName
                )
            ]
        )
    }

    func testKeepsFirstValidTopicForDuplicateID() throws {
        let result = try cleanTopics(
            json: """
            {
                "topics": [
                    {"id": "school", "name": ""},
                    {"id": "school", "name": "School"},
                    {"id": " school ", "name": "Duplicate"}
                ],
                "words": []
            }
            """
        )

        XCTAssertEqual(
            result.topics,
            [Topic(id: "school", name: "School")]
        )

        XCTAssertEqual(
            result.issues,
            [
                TopicCleaningIssue(
                    sourceIndex: 0,
                    reason: .invalidName
                ),
                TopicCleaningIssue(
                    sourceIndex: 2,
                    reason: .duplicateID("school")
                )
            ]
        )
    }

    func testPreservesSourceIndicesAfterDecodeFailure() throws {
        let result = try cleanTopics(
            json: """
            {
                "topics": [
                    123,
                    {"id": "school", "name": "School"},
                    {"id": "food", "name": ""}
                ],
                "words": []
            }
            """
        )

        XCTAssertEqual(
            result.topics,
            [Topic(id: "school", name: "School")]
        )

        XCTAssertEqual(
            result.issues.map { $0.sourceIndex },
            [0, 2]
        )

        guard let firstIssue = result.issues.first else {
            XCTFail("Phải ghi nhận lỗi decode")
            return
        }

        guard case .decodingFailure = firstIssue.reason else {
            XCTFail("Lỗi đầu tiên phải là lỗi decode")
            return
        }
    }
}
