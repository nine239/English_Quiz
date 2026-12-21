//
//  Word.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//

import Foundation

struct Word: Identifiable, Codable, Equatable {
    let id: String
    let topicID: String
    let text: String
    let meaning: String
    let example: String?
    let sourceIndex: Int
}
