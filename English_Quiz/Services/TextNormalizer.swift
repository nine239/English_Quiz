//
//  TextNormalizer.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import Foundation

enum TextNormalizer {

    static func normalize(_ text: String) -> String {
        let unicodeNormalized =
            text.precomposedStringWithCanonicalMapping

        let parts = unicodeNormalized.components(
            separatedBy: .whitespacesAndNewlines
        )

        return parts
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    static func comparisonKey(_ text: String) -> String {
        normalize(text).lowercased(
            with: Locale(identifier: "en_US_POSIX")
        )
    }
}
