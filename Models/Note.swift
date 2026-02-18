import Foundation

struct Note: Identifiable {
    let id: UUID
    let title: String
    let content: String
    var aiDescription: String?
    var isProcessing: Bool = false

    init(id: UUID = UUID(), title: String, content: String) {
        self.id = id
        self.title = title
        self.content = content
    }
}

struct CardStack: ObservableObject {
    @Published var cards: [Note] = []
    @Published var currentIndex: Int = 0

    var currentCard: Note? {
        guard currentIndex < cards.count else { return nil }
        return cards[currentIndex]
    }

    mutating func removeCurrentCard() {
        guard currentIndex < cards.count else { return }
        cards.remove(at: currentIndex)
        if currentIndex >= cards.count && currentIndex > 0 {
            currentIndex -= 1
        }
    }

    mutating func moveToNextCard() {
        if currentIndex < cards.count - 1 {
            currentIndex += 1
        }
    }
}
