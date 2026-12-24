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

    static func generate<R: RandomNumberGenerator>(
        for word: Word,
        in catalog: VocabularyCatalog,
        using generator: inout R
    ) -> Question? {
        let correctMeaning = TextNormalizer.normalize(word.meaning)
        guard !TextNormalizer.normalize(word.text).isEmpty,
              !correctMeaning.isEmpty else {
            return nil
        }

        let pool = distractorPool(for: word, in: catalog)
        guard pool.sameTopic.count + pool.otherTopics.count >= 3 else {
            return nil
        }

        // Choose from the same topic first; only fill missing slots from others.
        var wrongMeanings = Array(
            pool.sameTopic.shuffled(using: &generator).prefix(3)
        )
        let missingCount = 3 - wrongMeanings.count
        if missingCount > 0 {
            wrongMeanings += pool.otherTopics
                .shuffled(using: &generator)
                .prefix(missingCount)
        }

        // Assign IDs before shuffling, so the correct ID remains valid afterward.
        let options = ([correctMeaning] + wrongMeanings)
            .enumerated()
            .map { index, meaning in
                AnswerOption(id: "option-\(index)", text: meaning)
            }

        return Question(
            word: word,
            options: options.shuffled(using: &generator),
            correctOptionID: "option-0"
        )
    }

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
    
    private static func eligibleDistractorPool(
        for word: Word,
        in catalog: VocabularyCatalog
    ) -> DistractorPool? {
        guard !TextNormalizer.normalize(word.text).isEmpty,
              !TextNormalizer.normalize(word.meaning).isEmpty else {
            return nil
        }

        let pool = distractorPool(
            for: word,
            in: catalog
        )

        guard pool.sameTopic.count + pool.otherTopics.count >= 3 else {
            return nil
        }

        return pool
    }
    
    static func canGenerateQuestion(
        for word: Word,
        in catalog: VocabularyCatalog
    ) -> Bool {
        eligibleDistractorPool(
            for: word,
            in: catalog
        ) != nil
    }
    
    static func quizzableWords(
        in catalog: VocabularyCatalog
    ) -> [Word] {
        catalog.words.filter { word in
            canGenerateQuestion(
                for: word,
                in: catalog
            )
        }
    }
}
