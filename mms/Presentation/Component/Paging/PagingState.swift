import SwiftUI

struct PageData<T> {
    let data: [T]
    let total: Int
}

struct PagingState<T>: Equatable {
    static func == (_: PagingState<T>, _: PagingState<T>) -> Bool {
        false
    }

    var nextPage: Int = 1
    var hasMore: Bool = true
    var data: [T] = []
    var totalCount: Int = 0
    var error: Error?

    func isLoadedEmpty() -> Bool {
        !hasMore && data.isEmpty
    }
}

@Observable
class PagingSource<T> {
    struct PageResult {
        var data: [T]
        var totalCount: Int
        var hasMore: Bool
    }

    private let initialKey: Int
    private let loadMore: (Int) async throws -> Result<PageResult, Error>
    private var currentTask: Task<Void, Never>?

    var state = PagingState<T>()

    init(initialKey: Int, loadMore: @escaping (Int) async throws -> Result<PageResult, Error>) {
        self.initialKey = initialKey
        self.loadMore = loadMore
        state = PagingState<T>(nextPage: initialKey)
    }

    func reset() {
        currentTask?.cancel()
        state = PagingState<T>(nextPage: initialKey)
    }

    func loadNextPage() {
        currentTask = Task {
            do {
                state.error = nil
                if state.hasMore {
                    if Task.isCancelled { return }
                    let result = try await loadMore(state.nextPage)

                    if Task.isCancelled { return }
                    switch result {
                    case let .success(success):
                        state.hasMore = success.hasMore
                        if success.hasMore {
                            state.nextPage += 1
                        }

                        state.data += success.data
                        state.totalCount = success.totalCount
                    case let .failure(failure):
                        state.error = failure
                    }
                }
            } catch {
                state.error = error
            }
        }
    }
}
