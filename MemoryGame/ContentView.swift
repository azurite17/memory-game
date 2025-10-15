//
//  ContentView.swift
//  MemoryGame
//
//  Created by Madison Peterkin on 10/15/25.
//

import SwiftUI

struct ContentView: View {
    // MARK: - Card Model
    struct Card: Identifiable, Equatable {
        let id: Int
        let emoji: String
        var isFaceUp: Bool = false
        var isMatched: Bool = false
    }

    // MARK: - Game State
    @State private var cards: [Card] = []
    @State private var firstSelectedIndex: Int? = nil
    @State private var isProcessingSelection: Bool = false
    @State private var numberOfPairs: Int = 6 // default; adjustable via Picker

    // Emoji pool to build pairs from
    private let emojiPool: [String] = [
        "🐶","🐱","🐭","🐹","🐰","🦊","🐻","🐼","🐨","🐯",
        "🦁","🐮","🐷","🐸","🐵","🐔","🐧","🐦","🐤","🦆",
        "🦉","🦇","🐺","🦄","🐝","🦋","🐞","🐢","🐍","🦖"
    ]

    var body: some View {
        ZStack {
            // Pastel gradient background
            LinearGradient(colors: [Color(red: 1.00, green: 0.95, blue: 0.98),
                                    Color(red: 1.00, green: 0.92, blue: 0.96)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 12) {
            // Header controls
            HStack {
                Text("Memory Game")
                    .font(.title2).bold()
                        .foregroundStyle(Color(red: 0.45, green: 0.20, blue: 0.32))
                    Spacer()
                Button(action: resetGame) {
                        Text("Reset")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(Color(red: 1.00, green: 0.88, blue: 0.93))
                            .foregroundStyle(Color(red: 0.58, green: 0.22, blue: 0.37))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(red: 0.98, green: 0.78, blue: 0.86), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Stretch: Picker to choose number of pairs
            HStack(spacing: 12) {
                Text("Pairs:")
                Picker("Number of pairs", selection: $numberOfPairs) {
                    // at least two unique values; offer several
                    ForEach([2,4,6,8,10], id: \.self) { value in
                        Text("\(value)").tag(value)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: numberOfPairs) { _, _ in
                    resetGame()
                }
                Spacer()
            }

            // Grid of cards in a scroll view (another stretch hint)
            ScrollView {
                let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(cards) { card in
                        CardView(card: card)
                            .onTapGesture { handleTap(on: card) }
                            .animation(Animation.easeInOut(duration: 0.2), value: card.isFaceUp)
                            .animation(Animation.easeInOut(duration: 0.2), value: card.isMatched)
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal)
            }
            .padding()
        }
        .onAppear {
            resetGame()
        }
    }

    // MARK: - Intent
    private func resetGame() {
        firstSelectedIndex = nil
        isProcessingSelection = false

        let available = Array(emojiPool.shuffled().prefix(max(2, numberOfPairs)))
        var newDeck: [Card] = []
        var nextId = 0
        for emoji in available {
            newDeck.append(Card(id: nextId, emoji: emoji))
            nextId += 1
            newDeck.append(Card(id: nextId, emoji: emoji))
            nextId += 1
        }
        cards = newDeck.shuffled()
    }

    private func handleTap(on tappedCard: Card) {
        guard !isProcessingSelection else { return }
        guard let tappedIndex = cards.firstIndex(where: { $0.id == tappedCard.id }) else { return }
        guard !cards[tappedIndex].isMatched else { return }

        // Ignore taps on already face-up card
        if cards[tappedIndex].isFaceUp { return }

        // Flip the tapped card up
        cards[tappedIndex].isFaceUp = true

        if let firstIndex = firstSelectedIndex, firstIndex != tappedIndex {
            // Second selection
            isProcessingSelection = true
            let isMatch = cards[firstIndex].emoji == cards[tappedIndex].emoji
            if isMatch {
                // Mark both as matched and (optionally) fade them out
                cards[firstIndex].isMatched = true
                cards[tappedIndex].isMatched = true
                firstSelectedIndex = nil
                isProcessingSelection = false
            } else {
                // Flip both back after a short delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    cards[firstIndex].isFaceUp = false
                    cards[tappedIndex].isFaceUp = false
                    firstSelectedIndex = nil
                    isProcessingSelection = false
                }
            }
        } else {
            // First selection
            firstSelectedIndex = tappedIndex
        }
    }
}

#Preview {
    ContentView()
}

// MARK: - Card View
private struct CardView: View {
    let card: ContentView.Card

    var body: some View {
        ZStack {
            // Back of card
            if !card.isFaceUp {
                // Pastel pink back with subtle pattern
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 1.00, green: 0.92, blue: 0.96))
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(red: 0.98, green: 0.78, blue: 0.86), lineWidth: 1)
                VStack(spacing: 4) {
                    Circle().fill(Color.white.opacity(0.35)).frame(width: 6, height: 6)
                    Circle().fill(Color.white.opacity(0.25)).frame(width: 6, height: 6)
                    Circle().fill(Color.white.opacity(0.35)).frame(width: 6, height: 6)
                }
            } else {
                // Face of card
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                Text(card.emoji)
                    .font(.system(size: 32))
            }
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(red: 0.98, green: 0.80, blue: 0.88).opacity(0.6), lineWidth: 1)
        }
        .aspectRatio(2/3, contentMode: .fit)
        .opacity(card.isMatched ? 0 : 1)
    }
}
