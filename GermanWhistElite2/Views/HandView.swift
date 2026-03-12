import SwiftUI

/// Displays the human player's hand as draggable / tappable cards.
struct HandView: View {
    let cards:        [Card]
    let legalCards:   [Card]
    let selectedCard: Card?
    let dealtCards:   Set<UUID>
    let trump:        Suit
    let onSelect:     (Card) -> Void
    let onPlay:       (Card) -> Void

    @State private var dragOffset: CGSize  = .zero
    @State private var draggingCard: Card? = nil

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(cards.enumerated()), id: \.element.id) { idx, card in
                    let angle  = fanAngle(idx: idx, total: cards.count)
                    let offset = fanOffset(idx: idx, total: cards.count, width: geo.size.width)
                    let isSelected = selectedCard?.id == card.id
                    let isLegal    = legalCards.contains(card)
                    let isDragging = draggingCard?.id == card.id

                    CardView(
                        card:       card,
                        isSelected: isSelected,
                        isLegal:    isLegal
                    )
                    .rotationEffect(.degrees(angle))
                    .offset(x: offset, y: isSelected ? -18 : 0)
                    .offset(isDragging ? dragOffset : .zero)
                    .zIndex(isSelected ? 100 : isDragging ? 99 : Double(idx))
                    .opacity(dealtCards.contains(card.id) ? 1 : 0)
                    .gesture(
                        DragGesture(minimumDistance: 8)
                            .onChanged { val in
                                draggingCard = card
                                dragOffset   = val.translation
                            }
                            .onEnded { val in
                                let threshold: CGFloat = -60
                                if val.translation.height < threshold && isLegal {
                                    withAnimation(AC.playSpring) {
                                        dragOffset   = .zero
                                        draggingCard = nil
                                    }
                                    onPlay(card)
                                } else {
                                    withAnimation(AC.snapSpring) {
                                        dragOffset   = .zero
                                        draggingCard = nil
                                    }
                                    if isLegal { onSelect(card) }
                                }
                            }
                    )
                    .onTapGesture {
                        if isLegal { onSelect(card) }
                    }
                    .accessibilityElement()
                    .accessibilityLabel("\(card.displayName)\(isLegal ? " — playable" : "")")
                    .accessibilityAddTraits(isLegal ? .isButton : [])
                    .accessibilityAction { if isLegal { onSelect(card) } }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 130)
    }

    private func fanAngle(idx: Int, total: Int) -> Double {
        guard total > 1 else { return 0 }
        let spread = min(Double(total) * 3.5, 28.0)
        let step   = spread / Double(total - 1)
        return -spread / 2 + step * Double(idx)
    }

    private func fanOffset(idx: Int, total: Int, width: CGFloat) -> CGFloat {
        guard total > 1 else { return 0 }
        let maxSpread = min(width * 0.8, CGFloat(total) * 44)
        let step = maxSpread / CGFloat(total - 1)
        return -maxSpread / 2 + step * CGFloat(idx)
    }
}
