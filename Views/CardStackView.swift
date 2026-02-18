import SwiftUI

struct CardStackView: View {
    @StateObject var cardStack: CardStack
    @State private var notes: [Note] = []
    @State private var isLoading = true
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                HStack {
                    Text("BurnedNotes")
                        .font(.title)
                        .fontWeight(.bold)
                    Spacer()
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                .padding()

                if isLoading {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading your notes...")
                            .foregroundColor(.gray)
                    }
                    .frame(maxHeight: .infinity)
                } else if cardStack.cards.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                        Text("All done!")
                            .font(.headline)
                        Text("You've gone through all your notes.")
                            .foregroundColor(.gray)
                        Button(action: reloadNotes) {
                            Text("Load More Notes")
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                        .padding()
                    }
                    .frame(maxHeight: .infinity)
                } else if let currentCard = cardStack.currentCard {
                    VStack(spacing: 16) {
                        NoteCardView(
                            note: currentCard,
                            onSwipeLeft: handleSwipeLeft,
                            onSwipeRight: handleSwipeRight
                        )

                        HStack(spacing: 20) {
                            Button(action: handleSwipeLeft) {
                                VStack {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title)
                                    Text("Delete")
                                        .font(.caption)
                                }
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(10)
                            }

                            Button(action: handleSwipeRight) {
                                VStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title)
                                    Text("Keep")
                                        .font(.caption)
                                }
                                .foregroundColor(.green)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(10)
                            }
                        }
                        .padding()

                        Text("Card \(cardStack.currentIndex + 1) of \(cardStack.cards.count)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                }

                Spacer()
            }
            .background(Color(.systemBackground))
        }
        .onAppear {
            reloadNotes()
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }

    private func reloadNotes() {
        isLoading = true
        NotesService.shared.requestNotesAccess { granted in
            if granted {
                let fetchedNotes = NotesService.shared.fetchNotes()
                cardStack.cards = fetchedNotes
                cardStack.currentIndex = 0

                for (index, var note) in cardStack.cards.enumerated() {
                    Task {
                        note.isProcessing = true
                        cardStack.cards[index] = note
                        let description = await AIService.shared.generateDescription(for: note)
                        note.aiDescription = description
                        note.isProcessing = false
                        cardStack.cards[index] = note
                    }
                }

                isLoading = false
            } else {
                errorMessage = "Notes access was denied. Please enable it in Settings."
                showError = true
                isLoading = false
            }
        }
    }

    private func handleSwipeLeft() {
        if let currentCard = cardStack.currentCard {
            NotesService.shared.deleteReminder(currentCard)
        }
        cardStack.removeCurrentCard()

        if cardStack.cards.isEmpty {
            isLoading = false
        }
    }

    private func handleSwipeRight() {
        cardStack.moveToNextCard()
        if cardStack.currentIndex >= cardStack.cards.count {
            isLoading = false
        }
    }
}

#Preview {
    CardStackView(cardStack: CardStack())
}
