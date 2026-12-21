//
//  VocabularyFixtureTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//

import Foundation
import XCTest
@testable import English_Quiz

final class VocabularyFixtureTests: XCTestCase {

    func testVocabularyFixtureCanBeRead() throws {
        // 1. Tìm bundle chứa tài nguyên của test target.
        let bundle = Bundle(for: VocabularyFixtureTests.self)

        // 2. Tìm words.json.
        let fileURL = bundle.url(
            forResource: "words",
            withExtension: "json",
            subdirectory: "Fixtures"
        ) ?? bundle.url(
            forResource: "words",
            withExtension: "json"
        )

        // 3. Báo test thất bại nếu không tìm thấy file.
        let url = try XCTUnwrap(
            fileURL,
            "Không tìm thấy words.json trong test bundle"
        )

        // 4. Đọc nội dung file.
        let data = try Data(contentsOf: url)

        // 5. Kiểm tra file không rỗng.
        XCTAssertFalse(
            data.isEmpty,
            "File words.json không được rỗng"
        )

        // 6. Kiểm tra nội dung có cú pháp JSON hợp lệ.
        _ = try JSONSerialization.jsonObject(with: data)
        
        let payload = try JSONDecoder().decode(
            VocabularyPayload.self,
            from: data
        )

        XCTAssertEqual(payload.topics.count, 5)
        XCTAssertEqual(payload.words.count, 40)
    }
}
