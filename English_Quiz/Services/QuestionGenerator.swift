//
//  QuestionGenerator.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 24/12/26.
//

struct DistractorPool: Equatable {
    let sameTopic: [String]
    let otherTopics: [String]
}

enum QuestionGenerator {

    static func distractorPool(
        for word: Word,
        in catalog: VocabularyCatalog
    ) -> DistractorPool {
        let correctMeaningKey =
            TextNormalizer.comparisonKey(word.meaning)

        let questionWordKey =
            TextNormalizer.comparisonKey(word.text)

        var seenMeaningKeys: Set<String> = [
            correctMeaningKey
        ]

        var sameTopic: [String] = []
        var otherTopics: [String] = []

        let sameTopicWords = catalog.words.filter {
            $0.topicID == word.topicID
        }

        let otherTopicWords = catalog.words.filter {
            $0.topicID != word.topicID
        }

        // Xử lý cùng chủ đề trước để giữ ưu tiên
        // khi một nghĩa xuất hiện ở cả hai nhóm.
        let orderedWords = sameTopicWords + otherTopicWords

        for candidate in orderedWords {
            guard candidate.id != word.id else {
                continue
            }

            let candidateWordKey =
                TextNormalizer.comparisonKey(candidate.text)

            guard candidateWordKey != questionWordKey else {
                continue
            }

            let meaning = TextNormalizer.normalize(
                candidate.meaning
            )

            let meaningKey = TextNormalizer.comparisonKey(
                meaning
            )

            guard !meaningKey.isEmpty else {
                continue
            }

            guard seenMeaningKeys.insert(meaningKey).inserted else {
                continue
            }

            if candidate.topicID == word.topicID {
                sameTopic.append(meaning)
            } else {
                otherTopics.append(meaning)
            }
        }

        return DistractorPool(
            sameTopic: sameTopic,
            otherTopics: otherTopics
        )
    }
}
