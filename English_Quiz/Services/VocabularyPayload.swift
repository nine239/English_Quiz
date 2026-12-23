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
    
    let topicSourceIndices: [Int]
    let wordSourceIndices: [Int]
    
    let topicIssues: [RecordDecodingIssue]
    let wordIssues: [RecordDecodingIssue]
    
    private enum CodingKeys: String, CodingKey {
        case topics
        case words
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )
        
        let decodedTopics = try container.decode(
            LossyDecodableArray<RawTopic>.self,
            forKey: .topics
        )
        
        let decodedWords = try container.decode(
            LossyDecodableArray<RawWord>.self,
            forKey: .words
        )
        
        topics = decodedTopics.elements
        words = decodedWords.elements
        
        topicSourceIndices = decodedTopics.sourceIndices
        wordSourceIndices = decodedWords.sourceIndices
        
        topicIssues = decodedTopics.issues
        wordIssues = decodedWords.issues
    }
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
