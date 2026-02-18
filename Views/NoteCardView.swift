import SwiftUI

struct NoteCardView: View {
    let note: Note
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void

    @State private var offset: CGSize = .zero
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.8), Color.purple.opacity(0.8)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(radius: 8)

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(note.title)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(2)

                    Spacer()

                    if note.isProcessing {
                        ProgressView()
                            .tint(.white)
                    }
                }
                .padding(.top, 16)
                .padding(.horizontal, 16)

                Divider()
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Preview:")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .fontWeight(.semibold)

                    Text(note.content)
                        .font(.body)
                        .foregroundColor(.white)
                        .lineLimit(3)
                }
                .padding(.horizontal, 16)

                Divider()
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 8) {
                    Text("AI Summary:")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .fontWeight(.semibold)

                    if let description = note.aiDescription {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                            .lineLimit(4)
                    } else if note.isProcessing {
                        Text("Generating description...")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .italic()
                    } else {
                        Text("No description available")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                            .italic()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)

                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: 500)
        .offset(offset)
        .rotationEffect(.degrees(rotation), anchor: .center)
        .opacity(opacity)
        .gesture(
            DragGesture()
                .onChanged { value in
                    offset = value.translation
                    rotation = Double(value.translation.width / 10)
                }
                .onEnded { value in
                    if value.translation.width > 100 {
                        withAnimation(.easeOut(duration: 0.3)) {
                            offset = CGSize(width: 500, height: 0)
                            rotation = 20
                            opacity = 0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipeRight()
                        }
                    } else if value.translation.width < -100 {
                        withAnimation(.easeOut(duration: 0.3)) {
                            offset = CGSize(width: -500, height: 0)
                            rotation = -20
                            opacity = 0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onSwipeLeft()
                        }
                    } else {
                        withAnimation(.spring()) {
                            offset = .zero
                            rotation = 0
                            opacity = 1
                        }
                    }
                }
        )
    }
}

#Preview {
    NoteCardView(
        note: Note(title: "Sample Note", content: "This is a sample note content"),
        onSwipeLeft: {},
        onSwipeRight: {}
    )
    .padding()
}
