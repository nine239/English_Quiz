//
//  WordProgress.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

import Foundation

struct WordProgress: Codable, Equatable {
    let wordID: String
    let box: Int
    let nextDueDate: LocalDate?

    var isLearned: Bool {
        box >= 4
    }

    enum ValidationError: Error {
        case invalidWordID
        case invalidBox
    }

    init(
        wordID: String,
        box: Int = 1,
        nextDueDate: LocalDate? = nil
    ) throws {
        guard !wordID.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {
            throw ValidationError.invalidWordID
        }

        guard (1...5).contains(box) else {
            throw ValidationError.invalidBox
        }

        self.wordID = wordID
        self.box = box
        self.nextDueDate = nextDueDate
    }

    private enum CodingKeys: String, CodingKey {
        case wordID
        case box
        case nextDueDate
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        let wordID = try container.decode(
            String.self,
            forKey: .wordID
        )

        let box = try container.decode(
            Int.self,
            forKey: .box
        )

        let nextDueDate = try container.decodeIfPresent(
            LocalDate.self,
            forKey: .nextDueDate
        )

        do {
            try self.init(
                wordID: wordID,
                box: box,
                nextDueDate: nextDueDate
            )
        } catch {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Invalid word progress"
                )
            )
        }
    }
}
