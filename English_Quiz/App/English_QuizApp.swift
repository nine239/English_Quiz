//
//  English_QuizApp.swift
//  English_Quiz
//
//  Created by Nguyen Tuan Vinh on 21/12/26.
//

import SwiftUI

@main
struct English_QuizApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .preferredColorScheme(.light)
        }
    }
}

@MainActor
private struct AppRootView: View {
    @State private var viewModel: TopicListViewModel?
    @State private var startupError = false

    var body: some View {
        Group {
            if let viewModel {
                TopicListView(viewModel: viewModel)
            } else if startupError {
                VStack(spacing: 20) {
                    ContentUnavailableView(
                        "Chưa mở được ứng dụng",
                        systemImage: "externaldrive.badge.exclamationmark",
                        description: Text(
                            "Vui lòng thử lại để chuẩn bị dữ liệu học."
                        )
                    )

                    Button("Thử lại") {
                        prepare()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            } else {
                ProgressView("Đang chuẩn bị…")
            }
        }
        .task {
            if viewModel == nil {
                prepare()
            }
        }
    }

    private func prepare() {
        startupError = false

        do {
            let directory =
                try AppFileStorage.applicationDirectory()

            let cache = CatalogCache(
                directory: directory
            )

            let progressStore = ProgressStore(
                directory: directory
            )

            let repository = VocabularyRepository(
                api: VocabularyAPIClient(),
                cache: cache
            )

            viewModel = TopicListViewModel(
                repository: repository,
                progressStore: progressStore
            )
        } catch {
            startupError = true
        }
    }
}
