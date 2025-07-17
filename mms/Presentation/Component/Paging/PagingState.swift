import SwiftUI

struct PagingState<T> : Equatable {
    static func == (lhs: PagingState<T>, rhs: PagingState<T>) -> Bool {
        return false
    }
    
    var nextPage: Int = 1
    var hasMore: Bool = true
    var data: [T] = []
    var totalCount: Int = 0
    var error: Error?
}

@Observable
class PagingSource<T> {
    struct PageResult {
        var data: [T]
        var totalCount: Int
        var hasMore: Bool
    }

    private let loadMore: (Int) async throws -> Result<PageResult,Error>
    var state = PagingState<T>()

    init(loadMore: @escaping (Int) async throws -> Result<PageResult,Error>) {
        self.loadMore = loadMore
    }

    func reset() {
        state = PagingState<T>()
    }

    func loadNextPage() {
        Task {
            do {
                if state.hasMore {
                    let result = try await loadMore(state.nextPage)
                    
                    switch result {
                    case .success(let success):
                        state.hasMore = success.hasMore
                        if success.hasMore {
                            state.nextPage += 1
                        }

                        state.data += success.data
                        state.totalCount = success.totalCount
                    case .failure(let failure):
                        state.error = failure
                    }
                }
            } catch {
                state.error = error
            }
        }
    }
}
