//
//  TextNormalizerTests.swift
//  English_QuizTests
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import XCTest
@testable import English_Quiz

final class TextNormalizerTests: XCTestCase {

    func testRemovesLeadingAndTrailingWhitespace() {
        let result = TextNormalizer.normalize(
            "  Homework \n"
        )

        XCTAssertEqual(result, "Homework")
    }

    func testCollapsesWhitespaceInsideText() {
        let result = TextNormalizer.normalize(
            "bài   tập\tvề\nnhà"
        )

        XCTAssertEqual(result, "bài tập về nhà")
    }

    func testWhitespaceOnlyBecomesEmpty() {
        let result = TextNormalizer.normalize(
            " \t\n "
        )

        XCTAssertEqual(result, "")
    }

    func testComparisonKeyIgnoresCaseAndExtraWhitespace() {
        let first = TextNormalizer.comparisonKey(
            "  Homework "
        )

        let second = TextNormalizer.comparisonKey(
            "homework"
        )

        XCTAssertEqual(first, "homework")
        XCTAssertEqual(first, second)
    }

    func testPreservesVietnameseDiacritics() {
        let result = TextNormalizer.comparisonKey(
            "  BÀI TẬP VỀ NHÀ "
        )

        XCTAssertEqual(result, "bài tập về nhà")

        XCTAssertNotEqual(
            TextNormalizer.comparisonKey("ma"),
            TextNormalizer.comparisonKey("má")
        )
    }

    func testNormalizesUnicodeRepresentation() {
        // Hai cách biểu diễn chữ é bằng Unicode.
        let composed = "\u{00E9}"
        let decomposed = "e\u{0301}"

        let first = TextNormalizer.normalize(composed)
        let second = TextNormalizer.normalize(decomposed)

        XCTAssertEqual(
            Array(first.unicodeScalars),
            Array(second.unicodeScalars)
        )
    }
}
