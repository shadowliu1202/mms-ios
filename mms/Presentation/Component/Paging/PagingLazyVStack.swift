import SwiftUI

struct PagingLazyVStack<T: Identifiable, Content: View>: View {
    let pagingState: PagingState<T>
    let onLoadMore: () -> Void
    let itemView: (T) -> Content

    var body: some View {
        LazyVStack {
            ForEach(pagingState.data, id: \.id) { itemView($0) }

            if pagingState.hasMore {
                ProgressView()
                    .onAppear { onLoadMore() }
                    .id(pagingState.nextPage)
            }
        }
    }
}
