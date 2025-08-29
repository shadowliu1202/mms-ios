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

    private let loadMore: (Int) async throws -> Result<PageResult, Error>
    var state = PagingState<T>()
    private let initialKey: Int
    init(initialKey: Int, loadMore: @escaping (Int) async throws -> Result<PageResult, Error>) {
        self.initialKey = initialKey
        self.loadMore = loadMore
        self.state = PagingState<T>(nextPage: initialKey)
    }

    func reset() {
        state = PagingState<T>(nextPage: initialKey)
    }

    func loadNextPage() {
        Task {
            do {
                if state.hasMore {
                    let result = try await loadMore(state.nextPage)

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
