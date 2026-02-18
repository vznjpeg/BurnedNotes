import SwiftUI

struct ContentView: View {
    @StateObject private var cardStack = CardStack()

    var body: some View {
        CardStackView(cardStack: cardStack)
    }
}

#Preview {
    ContentView()
}
