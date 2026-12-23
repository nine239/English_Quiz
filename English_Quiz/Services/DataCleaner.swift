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
