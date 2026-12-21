//
//  VocabularyPayload.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 22/12/26.
//


import Foundation

struct VocabularyPayload: Decodable {
    let topics: [RawTopic]
    let words: [RawWord]
}

struct RawTopic: Decodable {
    let id: String?
    let name: String?
}

struct RawWord: Decodable {
    let id: String?
    let topicId: String?
    let word: String?
    let meaning: String?
    let example: String?
}