import SwiftUI

struct DiceGameView: View {
    let game: Game
    let change: ((inout Game) -> Void) -> Void
    let onFinish: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Someone picked by hand; otherwise the card follows whoever is next.
    @State private var picked: UUID?
    @State private var dice: [Int] = []
    @State private var editing: DiceBox?

    private var player: Player {
        picked.flatMap(game.player) ?? game.nextPlayer ?? game.players[0]
    }

    private var card: DiceCard { game.diceCard(for: player.id) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                playerTabs
                if !game.isDiceComplete { tray }
                scoreCard
            }
            .padding()
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if game.isDiceComplete {
                MainButton(title: Text("See the Result"), tint: game.kind.tint, action: onFinish)
            }
        }
        .sheet(item: $editing) { box in
            BoxSheet(player: player, box: box, card: card) { write($0, in: box) }
        }
    }

    private var playerTabs: some View {
        let leaders = game.leaders
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 8)], spacing: 8) {
            ForEach(game.players) { other in
                let isShown = other == player
                Button {
                    picked = other.id
                    dice = []
                } label: {
                    VStack(spacing: 2) {
                        HStack(spacing: 4) {
                            if leaders.contains(other.id) {
                                Image(systemName: "crown.fill").font(.caption2)
                            }
                            Text(other.name).font(.subheadline).lineLimit(1)
                        }
                        Text(game.total(for: other.id), format: .number)
                            .font(.title3.weight(.bold))
                            .monospacedDigit()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 6)
                    .foregroundStyle(isShown ? .white : .primary)
                    .background(isShown ? other.color : Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12).strokeBorder(other.color, lineWidth: 2)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(isShown ? .isSelected : [])
                .accessibilityIdentifier("score-\(other.name)")
            }
        }
    }

    // MARK: Dice

    private var tray: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { slot in
                    Button {
                        dice.remove(at: slot)
                    } label: {
                        Image(systemName: slot < dice.count ? "die.face.\(dice[slot]).fill" : "square.dashed")
                            .font(.system(size: 36))
                            .foregroundStyle(slot < dice.count ? AnyShapeStyle(player.color) : AnyShapeStyle(.tertiary))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(slot >= dice.count)
                    .accessibilityLabel(slot < dice.count ? Text("Remove \(dice[slot])") : Text("Empty die"))
                }
            }

            Text(dice.count == 5 ? "Tap a box to write its score" : "Tap the five dice you rolled")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                ForEach(1...6, id: \.self) { face in
                    Button {
                        dice.append(face)
                    } label: {
                        Image(systemName: "die.face.\(face)")
                            .font(.system(size: 28))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color(.tertiarySystemFill), in: .rect(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .disabled(dice.count == 5)
                    .opacity(dice.count == 5 ? 0.4 : 1)
                    .accessibilityLabel(Text(face, format: .number))
                    .accessibilityIdentifier("die-\(face)")
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    // MARK: Card

    private var scoreCard: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        return layout {
            VStack(spacing: 6) {
                ForEach(DiceBox.upper) { boxRow($0) }
                totalRow(Text("Bonus at 63"), value: Text(verbatim: "\(card.upperSum)/\(DiceCard.upperTarget)"),
                         isEarned: card.upperBonus > 0, bonus: card.upperBonus)
            }
            VStack(spacing: 6) {
                ForEach(DiceBox.lower) { boxRow($0) }
                if card.extraFiveAlikeBonus > 0 {
                    totalRow(Text("Extra 5 of a kind"), value: Text(verbatim: ""),
                             isEarned: true, bonus: card.extraFiveAlikeBonus)
                }
            }
        }
    }

    private func boxRow(_ box: DiceBox) -> some View {
        let mark = card.marks[box]
        let offer = mark == nil && dice.count == 5 ? card.mark(for: dice, in: box) : nil
        return Button {
            if let offer { write(offer, in: box) } else { editing = box }
        } label: {
            HStack(spacing: 4) {
                Text(box.name)
                    .font(.subheadline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 2)
                if let mark {
                    Text(mark.score, format: .number)
                        .font(.headline)
                        .monospacedDigit()
                } else if let offer {
                    Text((offer.score + (offer.extraFiveAlike ? DiceCard.extraFiveAlikePoints : 0)).signed)
                        .font(.headline)
                        .monospacedDigit()
                        .foregroundStyle(offer.score > 0 ? AnyShapeStyle(player.color) : AnyShapeStyle(.secondary))
                } else {
                    Image(systemName: "square.dashed").foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 42)
            .background(
                mark == nil ? Color(.secondarySystemGroupedBackground) : player.color.opacity(0.18),
                in: .rect(cornerRadius: 10)
            )
            .overlay {
                if let offer, offer.score > 0 {
                    RoundedRectangle(cornerRadius: 10).strokeBorder(player.color, lineWidth: 1.5)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("box-\(box.rawValue)")
    }

    private func totalRow(_ title: Text, value: Text, isEarned: Bool, bonus: Int) -> some View {
        HStack(spacing: 4) {
            title.lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 2)
            (isEarned ? Text(bonus.signed) : value).monospacedDigit().fontWeight(.semibold)
        }
        .font(.footnote)
        .foregroundStyle(isEarned ? AnyShapeStyle(.green) : AnyShapeStyle(.secondary))
        .padding(.horizontal, 10)
        .frame(minHeight: 42)
        .accessibilityElement(children: .combine)
    }

    private func write(_ mark: DiceMark?, in box: DiceBox) {
        let id = player.id
        change { $0.add(.box(player: id, box: box, mark: mark)) }
        dice = []
        picked = nil
    }
}

/// Writes or corrects one box by hand. It only offers scores the box can hold.
struct BoxSheet: View {
    let player: Player
    let box: DiceBox
    let card: DiceCard
    let onSave: (DiceMark?) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var isExtra = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 10) {
                        ForEach(box.possibleScores, id: \.self) { score in
                            Button {
                                save(DiceMark(score: score, extraFiveAlike: isExtra))
                            } label: {
                                Text(score, format: .number)
                                    .font(.title3.weight(.semibold))
                                    .monospacedDigit()
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(card.marks[box]?.score == score ? player.color : .primary)
                            .controlSize(.large)
                            .accessibilityIdentifier("value-\(score)")
                        }
                    }
                    .padding(.vertical, 6)
                } header: {
                    Text("Score")
                } footer: {
                    Text("0 means the roll missed this box.")
                }

                if box != .fiveAlike && card.earnsExtraFiveAlike {
                    Toggle("Another 5 of a kind, +100", isOn: $isExtra)
                }

                if card.marks[box] != nil {
                    Button("Empty this box", role: .destructive) { save(nil) }
                        .accessibilityIdentifier("emptyBox")
                }
            }
            .navigationTitle(Text(verbatim: "\(player.name) · \(box.name.string(in: locale))"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { isExtra = card.marks[box]?.extraFiveAlike ?? false }
        }
        .presentationDetents([.medium, .large])
    }

    private func save(_ mark: DiceMark?) {
        onSave(mark)
        dismiss()
    }
}
