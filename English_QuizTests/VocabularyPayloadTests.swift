//
//  VocabularyPayloadTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class VocabularyPayloadTests: XCTestCase {

    func testDecodesValidPayload() throws {
        let json = """
        {
            "topics": [
                {
                    "id": "school",
                    "name": "School"
                }
            ],
            "words": [
                {
                    "id": "w001",
                    "topicId": "school",
                    "word": "homework",
                    "meaning": "bài tập về nhà"
                }
            ]
        }
        """

        let data = Data(json.utf8)

        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: data
        )

        XCTAssertEqual(payload.topics.count, 1)
        XCTAssertEqual(payload.topics.first?.name, "School")
        XCTAssertEqual(payload.words.count, 1)
        XCTAssertEqual(payload.words.first?.word, "homework")
        XCTAssertNil(payload.words.first?.example)
    }

    func testRejectsMissingWordsArray() {
        let data = Data(#"{"topics": []}"#.utf8)

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                VocabularyPayload.self,
                from: data
            )
        )
    }

    func testRejectsWrongWordsType() {
        let data = Data(
            #"{"topics": [], "words": "invalid"}"#.utf8
        )

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                VocabularyPayload.self,
                from: data
            )
        )
    }

    func testRejectsMalformedJSON() {
        let data = Data("không phải JSON".utf8)

        XCTAssertThrowsError(
            try JSONDecoder().decode(
                VocabularyPayload.self,
                from: data
            )
        )
    }
    
    func testSkipsWordWithWrongFieldType() throws {
        let json = """
        {
            "topics": [],
            "words": [
                {
                    "id": "w001",
                    "word": "homework",
                    "meaning": "bài tập về nhà"
                },
                {
                    "id": "w002",
                    "word": 123,
                    "meaning": "thư viện"
                },
                {
                    "id": "w003",
                    "word": "teacher",
                    "meaning": "giáo viên"
                }
            ]
        }
        """

        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: Data(json.utf8)
        )

        XCTAssertEqual(
            payload.words.map { $0.id },
            ["w001", "w003"]
        )

        XCTAssertEqual(payload.wordSourceIndices, [0, 2])
        XCTAssertEqual(payload.wordIssues.count, 1)
        XCTAssertEqual(
            payload.wordIssues.first?.sourceIndex,
            1
        )
    }
    
    func testSkipsNonObjectWordRecords() throws {
        let json = """
        {
            "topics": [],
            "words": [
                123,
                null,
                "invalid",
                {
                    "id": "w001",
                    "word": "homework",
                    "meaning": "bài tập về nhà"
                }
            ]
        }
        """

        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: Data(json.utf8)
        )

        XCTAssertEqual(payload.words.count, 1)
        XCTAssertEqual(payload.words.first?.id, "w001")
        XCTAssertEqual(payload.wordSourceIndices, [3])

        XCTAssertEqual(
            payload.wordIssues.map { $0.sourceIndex },
            [0, 1, 2]
        )
    }
    
    func testPreservesNullMeaningForLaterValidation() throws {
        let json = """
        {
            "topics": [],
            "words": [
                {
                    "id": "w001",
                    "word": "homework",
                    "meaning": null
                }
            ]
        }
        """

        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: Data(json.utf8)
        )

        XCTAssertEqual(payload.words.count, 1)
        XCTAssertNil(payload.words.first?.meaning)
        XCTAssertTrue(payload.wordIssues.isEmpty)
    }
}
