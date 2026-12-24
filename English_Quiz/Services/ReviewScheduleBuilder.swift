enum ReviewScheduleBuilder {
    static func make(
        catalog: VocabularyCatalog,
        progressByWordID: [String: WordProgress],
        today: LocalDate
    ) -> ReviewSchedule {
        let items = catalog.words.compactMap { word -> ScheduledReview? in
            guard let progress = progressByWordID[word.id],
                  let dueDate = progress.nextDueDate else {
                return nil
            }

            return ScheduledReview(
                word: word,
                topicName: catalog.topics.first { $0.id == word.topicID }?.name
                    ?? word.topicID,
                box: progress.box,
                dueDate: dueDate
            )
        }.sorted {
            if $0.dueDate != $1.dueDate {
                return $0.dueDate < $1.dueDate
            }
            if $0.word.sourceIndex != $1.word.sourceIndex {
                return $0.word.sourceIndex < $1.word.sourceIndex
            }
            return $0.word.id < $1.word.id
        }

        return ReviewSchedule(
            due: items.filter { $0.dueDate <= today },
            upcoming: items.filter { $0.dueDate > today }
        )
    }
}
