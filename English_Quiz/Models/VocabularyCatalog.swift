//
//  VocabularyCatalog.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//

import Foundation

struct VocabularyCatalog: Codable, Equatable {
    let topics: [Topic]
    let words: [Word]
}
