//
//  LossyDecodableArray.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import Foundation

struct RecordDecodingIssue {
    let sourceIndex: Int
    let reason: String
}

struct LossyDecodableArray<Element: Decodable>: Decodable {
    let elements: [Element]
    let sourceIndices: [Int]
    let issues: [RecordDecodingIssue]

    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()

        var decodedElements: [Element] = []
        var decodedIndices: [Int] = []
        var decodingIssues: [RecordDecodingIssue] = []

        while !container.isAtEnd {
            let index = container.currentIndex

            // Lấy decoder riêng cho một phần tử.
            // Container được chuyển sang phần tử tiếp theo.
            let elementDecoder = try container.superDecoder()

            do {
                let element = try Element(from: elementDecoder)

                decodedElements.append(element)
                decodedIndices.append(index)
            } catch {
                decodingIssues.append(
                    RecordDecodingIssue(
                        sourceIndex: index,
                        reason: String(describing: error)
                    )
                )
            }
        }

        elements = decodedElements
        sourceIndices = decodedIndices
        issues = decodingIssues
    }
}
