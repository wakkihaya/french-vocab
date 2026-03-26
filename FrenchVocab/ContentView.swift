import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CategoryListView()
                .tabItem {
                    Label("Categories", systemImage: "rectangle.grid.2x2")
                }

            NotLearnedListView()
                .tabItem {
                    Label("Not Learned", systemImage: "bookmark.slash")
                }
        }
        .tint(.indigo)
    }
}
