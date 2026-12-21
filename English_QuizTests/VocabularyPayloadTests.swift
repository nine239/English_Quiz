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
}
