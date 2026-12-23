//
//  DataCleaner.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 23/12/26.
//

import Foundation

struct TopicCleaningIssue: Equatable {
    let sourceIndex: Int
    let reason: Reason

    enum Reason: Equatable {
        case invalidID
        case invalidName
        case duplicateID(String)
        case decodingFailure(String)
    }
}

struct TopicCleanResult {
    let topics: [Topic]
    let issues: [TopicCleaningIssue]
}

enum DataCleaner {

    static func cleanTopics(
        from payload: VocabularyPayload
    ) -> TopicCleanResult {
        var topics: [Topic] = []
        var seenIDs: Set<String> = []

        // Giữ lại các lỗi đã phát hiện ở bước decode.
        var issues = payload.topicIssues.map { issue in
            TopicCleaningIssue(
                sourceIndex: issue.sourceIndex,
                reason: .decodingFailure(issue.reason)
            )
        }

        for (rawTopic, sourceIndex) in zip(
            payload.topics,
            payload.topicSourceIndices
        ) {
            let id = TextNormalizer.normalize(
                rawTopic.id ?? ""
            )

            let name = TextNormalizer.normalize(
                rawTopic.name ?? ""
            )

            guard !id.isEmpty else {
                issues.append(
                    TopicCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidID
                    )
                )
                continue
            }

            guard !name.isEmpty else {
                issues.append(
                    TopicCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidName
                    )
                )
                continue
            }

            guard !seenIDs.contains(id) else {
                issues.append(
                    TopicCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .duplicateID(id)
                    )
                )
                continue
            }

            seenIDs.insert(id)

            topics.append(
                Topic(id: id, name: name)
            )
        }

        return TopicCleanResult(
            topics: topics,
            issues: issues.sorted {
                $0.sourceIndex < $1.sourceIndex
            }
        )
    }
}


struct WordCleaningIssue: Equatable {
    let sourceIndex: Int
    let reason: Reason

    enum Reason: Equatable {
        case invalidID
        case invalidTopicID
        case unknownTopicID(String)
        case invalidText
        case invalidMeaning
        case decodingFailure(String)
    }
}


struct WordCleanResult {
    let words: [Word]
    let issues: [WordCleaningIssue]
}

extension DataCleaner {

    static func cleanWords(
        from payload: VocabularyPayload,
        validTopics: [Topic]
    ) -> WordCleanResult {
        let validTopicIDs = Set(
            validTopics.map { $0.id }
        )

        var words: [Word] = []

        var issues = payload.wordIssues.map { issue in
            WordCleaningIssue(
                sourceIndex: issue.sourceIndex,
                reason: .decodingFailure(issue.reason)
            )
        }

        for (rawWord, sourceIndex) in zip(
            payload.words,
            payload.wordSourceIndices
        ) {
            let id = TextNormalizer.normalize(
                rawWord.id ?? ""
            )

            let topicID = TextNormalizer.normalize(
                rawWord.topicId ?? ""
            )

            let text = TextNormalizer.normalize(
                rawWord.word ?? ""
            )

            let meaning = TextNormalizer.normalize(
                rawWord.meaning ?? ""
            )

            guard !id.isEmpty else {
                issues.append(
                    WordCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidID
                    )
                )
                continue
            }

            guard !topicID.isEmpty else {
                issues.append(
                    WordCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidTopicID
                    )
                )
                continue
            }

            guard validTopicIDs.contains(topicID) else {
                issues.append(
                    WordCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .unknownTopicID(topicID)
                    )
                )
                continue
            }

            guard !text.isEmpty else {
                issues.append(
                    WordCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidText
                    )
                )
                continue
            }

            guard !meaning.isEmpty else {
                issues.append(
                    WordCleaningIssue(
                        sourceIndex: sourceIndex,
                        reason: .invalidMeaning
                    )
                )
                continue
            }

            let normalizedExample = TextNormalizer.normalize(
                rawWord.example ?? ""
            )

            let example: String? = normalizedExample.isEmpty
                ? nil
                : normalizedExample

            words.append(
                Word(
                    id: id,
                    topicID: topicID,
                    text: text,
                    meaning: meaning,
                    example: example,
                    sourceIndex: sourceIndex
                )
            )
        }

        return WordCleanResult(
            words: words,
            issues: issues.sorted {
                $0.sourceIndex < $1.sourceIndex
            }
        )
    }
}
