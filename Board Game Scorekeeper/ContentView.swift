import SwiftUI

// MARK: - Models
enum GameType {
    case scrabble
    case yahtzee
    case rummikub
    case custom
}

struct Player: Identifiable {
    let id = UUID()
    var name: String
    var score: Int = 0
    var color: Color
}

// Yahtzee-specific models
enum YahtzeeCategory: String, CaseIterable {
    case ones = "Ones"
    case twos = "Twos"
    case threes = "Threes"
    case fours = "Fours"
    case fives = "Fives"
    case sixes = "Sixes"
    case threeOfKind = "3 of a Kind"
    case fourOfKind = "4 of a Kind"
    case fullHouse = "Full House"
    case smallStraight = "Small Straight"
    case largeStraight = "Large Straight"
    case yahtzee = "Yahtzee"
    case chance = "Chance"
    
    var isUpperSection: Bool {
        switch self {
        case .ones, .twos, .threes, .fours, .fives, .sixes:
            return true
        default:
            return false
        }
    }
    
    var fixedScore: Int? {
        switch self {
        case .fullHouse: return 25
        case .smallStraight: return 30
        case .largeStraight: return 40
        case .yahtzee: return 50
        default: return nil
        }
    }
}

class YahtzeePlayer: Identifiable, ObservableObject {
    let id = UUID()
    var name: String
    var color: Color
    @Published var scores: [YahtzeeCategory: Int] = [:]
    @Published var yahtzeeBonus: Int = 0
    
    init(name: String, color: Color) {
        self.name = name
        self.color = color
    }
    
    var upperSectionTotal: Int {
        YahtzeeCategory.allCases.filter { $0.isUpperSection }.reduce(0) { sum, category in
            sum + (scores[category] ?? 0)
        }
    }
    
    var upperBonus: Int {
        upperSectionTotal >= 63 ? 35 : 0
    }
    
    var upperTotal: Int {
        upperSectionTotal + upperBonus
    }
    
    var lowerSectionTotal: Int {
        YahtzeeCategory.allCases.filter { !$0.isUpperSection }.reduce(0) { sum, category in
            sum + (scores[category] ?? 0)
        }
    }
    
    var grandTotal: Int {
        upperTotal + lowerSectionTotal + yahtzeeBonus
    }
}

// MARK: - Yahtzee Game View Model
class YahtzeeGameViewModel: ObservableObject {
    @Published var players: [YahtzeePlayer]
    @Published var currentPlayerIndex = 0
    
    var currentPlayer: YahtzeePlayer {
        players[currentPlayerIndex]
    }
    
    init(playerNames: [(String, Color)]) {
        self.players = playerNames.map { YahtzeePlayer(name: $0.0, color: $0.1) }
    }
}

// MARK: - Home View
struct HomeView: View {
    @State private var showingScrabbleSetup = false
    @State private var showingYahtzeeSetup = false
    @State private var showingRummikubSetup = false
    @State private var showingCustomSetup = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88)
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Board Game\nScorekeeper")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                    
                    ScrollView {
                        VStack(spacing: 20) {
                            Button(action: { showingScrabbleSetup = true }) {
                                GameCard(
                                    icon: "character.book.closed.fill",
                                    title: "SCRABBLE",
                                    subtitle: "Word Game Scorekeeper",
                                    colors: [Color(red: 0.8, green: 0.3, blue: 0.3), Color(red: 0.6, green: 0.2, blue: 0.2)]
                                )
                            }
                            
                            Button(action: { showingYahtzeeSetup = true }) {
                                GameCard(
                                    icon: "dice.fill",
                                    title: "YAHTZEE",
                                    subtitle: "Dice Game Scorekeeper",
                                    colors: [Color(red: 0.3, green: 0.6, blue: 0.9), Color(red: 0.2, green: 0.4, blue: 0.7)]
                                )
                            }
                            
                            Button(action: { showingRummikubSetup = true }) {
                                GameCard(
                                    icon: "square.grid.3x3.fill",
                                    title: "RUMMIKUB",
                                    subtitle: "Tile Game Scorekeeper",
                                    colors: [Color(red: 0.9, green: 0.5, blue: 0.2), Color(red: 0.7, green: 0.3, blue: 0.1)]
                                )
                            }
                            
                            Button(action: { showingCustomSetup = true }) {
                                GameCard(
                                    icon: "slider.horizontal.3",
                                    title: "CUSTOM GAME",
                                    subtitle: "Create Your Own Scorekeeper",
                                    colors: [Color(red: 0.5, green: 0.3, blue: 0.7), Color(red: 0.3, green: 0.2, blue: 0.5)]
                                )
                            }
                        }
                        .padding(.horizontal, 40)
                    }
                    
                    Spacer()
                }
                .padding(.top, 60)
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingScrabbleSetup) {
                PlayerSetupView(gameType: .scrabble)
            }
            .sheet(isPresented: $showingYahtzeeSetup) {
                PlayerSetupView(gameType: .yahtzee)
            }
            .sheet(isPresented: $showingRummikubSetup) {
                PlayerSetupView(gameType: .rummikub)
            }
            .sheet(isPresented: $showingCustomSetup) {
                CustomGameSetupView()
            }
        }
    }
}

// MARK: - Game Card Component
struct GameCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let colors: [Color]
    
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(.white)
            
            Text(title)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text(subtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(
            LinearGradient(
                colors: colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.2), radius: 10, y: 5)
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    let confettiCount = 50
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<confettiCount, id: \.self) { index in
                ConfettiPiece(index: index, animate: $animate)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 2.5)) {
                animate = true
            }
        }
    }
}

struct ConfettiPiece: View {
    let index: Int
    @Binding var animate: Bool
    
    let colors: [Color] = [.red, .blue, .green, .yellow, .orange, .purple, .pink]
    
    var randomColor: Color {
        colors[index % colors.count]
    }
    
    var randomX: CGFloat {
        CGFloat.random(in: 0...UIScreen.main.bounds.width)
    }
    
    var randomDelay: Double {
        Double.random(in: 0...0.5)
    }
    
    var randomRotation: Double {
        Double.random(in: 0...360)
    }
    
    var body: some View {
        Circle()
            .fill(randomColor)
            .frame(width: 10, height: 10)
            .position(x: randomX, y: animate ? UIScreen.main.bounds.height + 100 : -20)
            .rotationEffect(.degrees(animate ? randomRotation * 4 : randomRotation))
            .opacity(animate ? 0 : 1)
            .animation(.easeOut(duration: 2.5).delay(randomDelay), value: animate)
    }
}

// MARK: - Yahtzee Game View
struct YahtzeeGameView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var dismissToHome: Bool
    @StateObject private var viewModel: YahtzeeGameViewModel
    @State private var showingEndGameAlert = false
    @State private var showWinnerScreen = false
    @State private var selectedCategory: YahtzeeCategory?
    @State private var scoreInput = ""
    
    init(playerNames: [(String, Color)], dismissToHome: Binding<Bool>) {
        self._dismissToHome = dismissToHome
        self._viewModel = StateObject(wrappedValue: YahtzeeGameViewModel(playerNames: playerNames))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                mainContent
            }
            .overlay(scoreInputOverlay)
            .navigationBarItems(leading: endGameButton)
            .navigationBarTitleDisplayMode(.inline)
            .alert("End Game?", isPresented: $showingEndGameAlert) {
                Button("Cancel", role: .cancel) { }
                Button("End Game", role: .destructive) { showWinnerScreen = true }
            } message: {
                Text("Are you sure you want to end the game?")
            }
            .fullScreenCover(isPresented: $showWinnerScreen, onDismiss: { dismiss() }) {
                YahtzeeWinnerView(dismissAll: $dismissToHome, players: viewModel.players)
            }
            .onChange(of: dismissToHome) { newValue in
                if newValue { dismiss() }
            }
        }
    }
    
    private var mainContent: some View {
        VStack(spacing: 15) {
            headerView
            playerTabsView
            scorecardScrollView
        }
    }
    
    private var headerView: some View {
        Text("YAHTZEE")
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .foregroundColor(Color(red: 0.3, green: 0.6, blue: 0.9))
            .padding(.top, 10)
    }
    
    private var playerTabsView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(viewModel.players.enumerated()), id: \.element.id) { index, player in
                    PlayerTabButton(
                        player: player,
                        isSelected: viewModel.currentPlayerIndex == index,
                        onTap: { viewModel.currentPlayerIndex = index }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var scorecardScrollView: some View {
        ScrollView {
            VStack(spacing: 15) {
                upperSectionView
                lowerSectionView
                grandTotalView
            }
            .padding(.horizontal)
        }
    }
    
    private var upperSectionView: some View {
        VStack(spacing: 10) {
            Text("UPPER SECTION")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(YahtzeeCategory.allCases.filter { $0.isUpperSection }, id: \.self) { category in
                CategoryRow(
                    category: category,
                    player: viewModel.currentPlayer,
                    isSelected: selectedCategory == category,
                    onTap: {
                        if viewModel.currentPlayer.scores[category] == nil {
                            selectedCategory = category
                            scoreInput = ""
                        }
                    }
                )
            }
            upperSectionTotals
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
    }
    
    private var upperSectionTotals: some View {
        Group {
            HStack {
                Text("Subtotal")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Text("\(viewModel.currentPlayer.upperSectionTotal)")
                    .font(.system(size: 18, weight: .bold))
            }
            .padding().background(Color.gray.opacity(0.1)).cornerRadius(8)
            
            HStack {
                Text("Bonus (≥63)")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Text("\(viewModel.currentPlayer.upperBonus)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(viewModel.currentPlayer.upperBonus > 0 ? .green : .primary)
            }
            .padding().background(Color.gray.opacity(0.1)).cornerRadius(8)
            
            HStack {
                Text("Total")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Text("\(viewModel.currentPlayer.upperTotal)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(viewModel.currentPlayer.color)
            }
            .padding().background(viewModel.currentPlayer.color.opacity(0.15)).cornerRadius(8)
        }
    }
    
    private var lowerSectionView: some View {
        VStack(spacing: 10) {
            Text("LOWER SECTION")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ForEach(YahtzeeCategory.allCases.filter { !$0.isUpperSection }, id: \.self) { category in
                CategoryRow(
                    category: category,
                    player: viewModel.currentPlayer,
                    isSelected: selectedCategory == category,
                    onTap: {
                        if viewModel.currentPlayer.scores[category] == nil {
                            selectedCategory = category
                            scoreInput = ""
                        }
                    }
                )
            }
            lowerSectionTotals
        }
        .padding().background(Color.white).cornerRadius(15)
    }
    
    private var lowerSectionTotals: some View {
        Group {
            HStack {
                Text("Yahtzee Bonus")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                Text("\(viewModel.currentPlayer.yahtzeeBonus)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(viewModel.currentPlayer.yahtzeeBonus > 0 ? .green : .primary)
                
                Button(action: { viewModel.currentPlayer.yahtzeeBonus += 100 }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color(red: 0.3, green: 0.6, blue: 0.9))
                }
            }
            .padding().background(Color.gray.opacity(0.1)).cornerRadius(8)
            
            HStack {
                Text("Lower Total")
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Text("\(viewModel.currentPlayer.lowerSectionTotal)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(viewModel.currentPlayer.color)
            }
            .padding().background(viewModel.currentPlayer.color.opacity(0.15)).cornerRadius(8)
        }
    }
    
    private var grandTotalView: some View {
        HStack {
            Text("GRAND TOTAL")
                .font(.system(size: 20, weight: .bold))
            Spacer()
            Text("\(viewModel.currentPlayer.grandTotal)")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(viewModel.currentPlayer.color)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [viewModel.currentPlayer.color.opacity(0.3), viewModel.currentPlayer.color.opacity(0.15)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.1), radius: 5)
    }
    
    private var scoreInputOverlay: some View {
        Group {
            if let category = selectedCategory {
                ScoreInputPanel(
                    category: category,
                    scoreInput: $scoreInput,
                    onSubmit: {
                        if let score = Int(scoreInput), score >= 0 {
                            viewModel.currentPlayer.scores[category] = score
                            selectedCategory = nil
                            scoreInput = ""
                        }
                    },
                    onCancel: {
                        selectedCategory = nil
                        scoreInput = ""
                    }
                )
                .transition(.move(edge: .bottom))
            }
        }
    }
    
    private var endGameButton: some View {
        Button("End Game") { showingEndGameAlert = true }
    }
}

// MARK: - Player Tab Button
struct PlayerTabButton: View {
    let player: YahtzeePlayer
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 5) {
                Text(player.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isSelected ? .white : player.color)
                
                Text("\(player.grandTotal)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? .white : player.color)
            }
            .padding(.horizontal, 20).padding(.vertical, 10)
            .background(isSelected ? player.color : Color.white)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(player.color, lineWidth: 2))
        }
    }
}

// MARK: - Category Row
struct CategoryRow: View {
    let category: YahtzeeCategory
    @ObservedObject var player: YahtzeePlayer
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(category.rawValue)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                
                if let fixedScore = category.fixedScore {
                    Text("(\(fixedScore) pts)")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                if let score = player.scores[category] {
                    Text("\(score)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(player.color)
                } else {
                    Image(systemName: "square.dashed")
                        .foregroundColor(.gray).font(.system(size: 20))
                }
            }
            .padding()
            .background(isSelected ? player.color.opacity(0.2) : (player.scores[category] != nil ? Color.gray.opacity(0.05) : Color.clear))
            .cornerRadius(8)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(isSelected ? player.color : Color.clear, lineWidth: 2))
        }
        .disabled(player.scores[category] != nil)
    }
}

// MARK: - Score Input Panel
struct ScoreInputPanel: View {
    let category: YahtzeeCategory
    @Binding var scoreInput: String
    let onSubmit: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 15) {
            Text("Enter score for \(category.rawValue)")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
            
            Text(scoreInput.isEmpty ? "0" : scoreInput)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .foregroundColor(Color(red: 0.3, green: 0.6, blue: 0.9))
                .frame(maxWidth: .infinity).padding()
                .background(Color.gray.opacity(0.1)).cornerRadius(12)
            
            if let fixedScore = category.fixedScore {
                HStack(spacing: 10) {
                    Button(action: { scoreInput = "0" }) {
                        Text("0 (Miss)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.red.opacity(0.7)).cornerRadius(10)
                    }
                    
                    Button(action: { scoreInput = "\(fixedScore)" }) {
                        Text("\(fixedScore) (Score)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.green.opacity(0.7)).cornerRadius(10)
                    }
                }
            } else {
                VStack(spacing: 10) {
                    ForEach(0..<3) { row in
                        HStack(spacing: 10) {
                            ForEach(1...3, id: \.self) { col in
                                let number = row * 3 + col
                                Button(action: { scoreInput += "\(number)" }) {
                                    Text("\(number)")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                        .frame(maxWidth: .infinity).frame(height: 50)
                                        .background(Color.white).cornerRadius(10)
                                }
                            }
                        }
                    }
                    
                    HStack(spacing: 10) {
                        Button(action: { scoreInput = "" }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity).frame(height: 50)
                                .background(Color.white).cornerRadius(10)
                        }
                        
                        Button(action: { scoreInput += "0" }) {
                            Text("0")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                .frame(maxWidth: .infinity).frame(height: 50)
                                .background(Color.white).cornerRadius(10)
                        }
                        
                        Button(action: {
                            if !scoreInput.isEmpty { scoreInput.removeLast() }
                        }) {
                            Image(systemName: "delete.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.orange)
                                .frame(maxWidth: .infinity).frame(height: 50)
                                .background(Color.white).cornerRadius(10)
                        }
                    }
                }
            }
            
            HStack(spacing: 10) {
                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(Color.gray).cornerRadius(12)
                }
                
                Button(action: onSubmit) {
                    Text("Submit")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(scoreInput.isEmpty ? Color.gray : Color(red: 0.3, green: 0.7, blue: 0.4))
                        .cornerRadius(12)
                }
                .disabled(scoreInput.isEmpty)
            }
        }
        .padding().background(Color.white).cornerRadius(20)
        .shadow(color: .black.opacity(0.2), radius: 10)
        .padding(.horizontal).padding(.bottom, 20)
    }
}

// MARK: - Yahtzee Winner View
struct YahtzeeWinnerView: View {
    @Binding var dismissAll: Bool
    let players: [YahtzeePlayer]
    @State private var showConfetti = true
    
    var winner: YahtzeePlayer {
        players.max(by: { $0.grandTotal < $1.grandTotal }) ?? players[0]
    }
    
    var sortedPlayers: [YahtzeePlayer] {
        players.sorted(by: { $0.grandTotal > $1.grandTotal })
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                    .shadow(color: Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.3), radius: 10)
                
                VStack(spacing: 10) {
                    Text("WINNER!")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                    
                    Text(winner.name)
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(winner.color)
                    
                    Text("\(winner.grandTotal) points")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white).shadow(color: .black.opacity(0.1), radius: 10))
                
                VStack(spacing: 15) {
                    Text("Final Scores")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                    
                    ForEach(Array(sortedPlayers.enumerated()), id: \.element.id) { index, player in
                        HStack {
                            Text("\(index + 1).")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.gray)
                                .frame(width: 40, alignment: .leading)
                            
                            Circle().fill(player.color).frame(width: 40, height: 40)
                            
                            Text(player.name)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                            
                            Spacer()
                            
                            Text("\(player.grandTotal)")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(player.color)
                            
                            if index == 0 {
                                Image(systemName: "crown.fill")
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                                    .font(.system(size: 24))
                            }
                        }
                        .padding()
                        .background(index == 0 ? Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.15) : Color.white)
                        .cornerRadius(12)
                    }
                }
                .padding().background(Color.white.opacity(0.5)).cornerRadius(20)
                
                Spacer()
                
                Button(action: { dismissAll = true }) {
                    Text("Back to Home")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(20)
                        .background(Color(red: 0.3, green: 0.6, blue: 0.9))
                        .cornerRadius(15)
                }
                .padding(.horizontal).padding(.bottom, 30)
            }
            .padding()
            
            if showConfetti { ConfettiView() }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showConfetti = false
            }
        }
    }
}

// MARK: - Player Setup View
struct PlayerSetupView: View {
    @Environment(\.dismiss) var dismiss
    let gameType: GameType
    var customGameName: String = ""
    var allowNegativeScores: Bool = false
    @State private var players: [Player] = []
    @State private var newPlayerName = ""
    @State private var showingGame = false
    @State private var dismissToHome = false
    
    let playerColors: [Color] = [
        Color(red: 0.2, green: 0.5, blue: 0.8),
        Color(red: 0.9, green: 0.4, blue: 0.3),
        Color(red: 0.3, green: 0.7, blue: 0.4),
        Color(red: 0.9, green: 0.6, blue: 0.2),
        Color(red: 0.6, green: 0.3, blue: 0.7),
        Color(red: 0.2, green: 0.7, blue: 0.7)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Text("Add Players")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                        .padding(.top, 20)
                    
                    HStack {
                        TextField("Player name", text: $newPlayerName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .font(.system(size: 18))
                        
                        Button(action: addPlayer) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Color(red: 0.8, green: 0.3, blue: 0.3))
                        }
                        .disabled(newPlayerName.isEmpty || players.count >= 6)
                    }
                    .padding(.horizontal)
                    
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(players) { player in
                                HStack {
                                    Circle().fill(player.color).frame(width: 40, height: 40)
                                    
                                    Text(player.name)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                    
                                    Spacer()
                                    
                                    Button(action: { removePlayer(player) }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.gray)
                                            .font(.system(size: 24))
                                    }
                                }
                                .padding().background(Color.white).cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    Button(action: { showingGame = true }) {
                        Text("Start Game")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(20)
                            .background(players.count >= 2 ? Color(red: 0.3, green: 0.7, blue: 0.4) : Color.gray)
                            .cornerRadius(15)
                    }
                    .disabled(players.count < 2)
                    .padding(.horizontal).padding(.bottom, 30)
                }
            }
            .navigationBarItems(leading: Button("Cancel") { dismiss() })
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(isPresented: $showingGame) {
                if gameType == .scrabble {
                    GameView(players: $players, dismissToHome: $dismissToHome)
                } else if gameType == .yahtzee {
                    YahtzeeGameView(playerNames: players.map { ($0.name, $0.color) }, dismissToHome: $dismissToHome)
                } else if gameType == .rummikub {
                    RummikubGameView(players: $players, dismissToHome: $dismissToHome)
                } else {
                    CustomGameView(players: $players, dismissToHome: $dismissToHome, gameName: customGameName, allowNegativeScores: allowNegativeScores)
                }
            }
            .onChange(of: dismissToHome) { newValue in
                if newValue { dismiss() }
            }
        }
    }
    
    func addPlayer() {
        guard !newPlayerName.isEmpty else { return }
        let color = playerColors[players.count % playerColors.count]
        players.append(Player(name: newPlayerName, score: 0, color: color))
        newPlayerName = ""
    }
    
    func removePlayer(_ player: Player) {
        players.removeAll { $0.id == player.id }
    }
}

// MARK: - Scrabble Game View
struct GameView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var players: [Player]
    @Binding var dismissToHome: Bool
    @State private var currentPlayerIndex = 0
    @State private var scoreToAdd = ""
    @State private var showingEndGameAlert = false
    @State private var showWinnerScreen = false
    @State private var lastAction: (playerIndex: Int, points: Int)?
    @State private var showConfetti = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("SCRABBLE")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.8, green: 0.3, blue: 0.3))
                        .padding(.top, 10)
                    
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                                PlayerScoreCard(
                                    player: player,
                                    isCurrentPlayer: index == currentPlayerIndex,
                                    isWinning: player.score == players.max(by: { $0.score < $1.score })?.score && player.score > 0
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 15) {
                        Text("Current Turn: \(players[currentPlayerIndex].name)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(players[currentPlayerIndex].color)
                        
                        Text(scoreToAdd.isEmpty ? "0" : scoreToAdd)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(players[currentPlayerIndex].color)
                            .frame(maxWidth: .infinity).padding()
                            .background(Color.gray.opacity(0.1)).cornerRadius(12)
                        
                        VStack(spacing: 10) {
                            ForEach(0..<3) { row in
                                HStack(spacing: 10) {
                                    ForEach(1...3, id: \.self) { col in
                                        let number = row * 3 + col
                                        Button(action: { scoreToAdd += "\(number)" }) {
                                            Text("\(number)")
                                                .font(.system(size: 28, weight: .semibold))
                                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                                .frame(maxWidth: .infinity).frame(height: 55)
                                                .background(Color.white).cornerRadius(10)
                                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                        }
                                    }
                                }
                            }
                            
                            HStack(spacing: 10) {
                                Button(action: { scoreToAdd = "" }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: { scoreToAdd += "0" }) {
                                    Text("0")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: {
                                    if let score = Int(scoreToAdd), score > 0 {
                                        addScore(score)
                                        scoreToAdd = ""
                                        nextTurn()
                                    }
                                }) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(scoreToAdd.isEmpty || scoreToAdd == "0" ? Color.gray : Color(red: 0.3, green: 0.7, blue: 0.4))
                                        .cornerRadius(10)
                                }
                                .disabled(scoreToAdd.isEmpty || scoreToAdd == "0")
                            }
                        }
                        
                        Button(action: {
                            let wordScore = Int(scoreToAdd) ?? 0
                            let totalScore = wordScore + 50
                            addScore(totalScore)
                            scoreToAdd = ""
                            showConfetti = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                showConfetti = false
                                nextTurn()
                            }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "star.fill").font(.system(size: 18))
                                Text("BINGO +50").font(.system(size: 18, weight: .bold))
                                Image(systemName: "star.fill").font(.system(size: 18))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(LinearGradient(colors: [Color(red: 1.0, green: 0.84, blue: 0.0), Color(red: 0.85, green: 0.65, blue: 0.13)], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(12)
                            .shadow(color: Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.3), radius: 5, y: 3)
                        }
                    }
                    .padding().background(Color.white).cornerRadius(20).shadow(color: .black.opacity(0.1), radius: 5)
                    .padding(.horizontal).padding(.bottom, 20)
                }
            }
            .overlay(showConfetti ? ConfettiView() : nil)
            .navigationBarItems(
                leading: Button("End Game") { showingEndGameAlert = true },
                trailing: Button(action: undoLastScore) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.uturn.backward")
                        Text("Undo")
                    }
                    .foregroundColor(lastAction != nil ? .blue : .gray)
                }
                .disabled(lastAction == nil)
            )
            .navigationBarTitleDisplayMode(.inline)
            .alert("End Game?", isPresented: $showingEndGameAlert) {
                Button("Cancel", role: .cancel) { }
                Button("End Game", role: .destructive) { showWinnerScreen = true }
            } message: {
                Text("Are you sure you want to end the game?")
            }
            .fullScreenCover(isPresented: $showWinnerScreen, onDismiss: { dismiss() }) {
                WinnerView(dismissAll: $dismissToHome, players: players)
            }
            .onChange(of: dismissToHome) { newValue in
                if newValue { dismiss() }
            }
        }
    }
    
    func addScore(_ points: Int) {
        lastAction = (playerIndex: currentPlayerIndex, points: points)
        players[currentPlayerIndex].score += points
    }
    
    func nextTurn() {
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }
    
    func undoLastScore() {
        guard let action = lastAction else { return }
        players[action.playerIndex].score -= action.points
        currentPlayerIndex = action.playerIndex
        lastAction = nil
    }
}

// MARK: - Player Score Card
struct PlayerScoreCard: View {
    let player: Player
    let isCurrentPlayer: Bool
    let isWinning: Bool
    
    var body: some View {
        HStack {
            Circle()
                .fill(player.color)
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: isWinning ? "crown.fill" : "person.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                
                if isCurrentPlayer {
                    Text("Current Turn")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(player.color)
                }
            }
            
            Spacer()
            
            Text("\(player.score)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(player.color)
        }
        .padding()
        .background(isCurrentPlayer ? player.color.opacity(0.15) : Color.white)
        .cornerRadius(15)
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(isCurrentPlayer ? player.color : Color.clear, lineWidth: 3))
        .shadow(color: .black.opacity(0.1), radius: 5)
    }
}

// MARK: - Custom Game Setup View
struct CustomGameSetupView: View {
    @Environment(\.dismiss) var dismiss
    @State private var gameName = ""
    @State private var allowNegativeScores = false
    @State private var showingPlayerSetup = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Text("Custom Game")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.3, blue: 0.7))
                        .padding(.top, 20)
                    
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Game Name")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                            
                            TextField("Enter game name", text: $gameName)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.system(size: 18))
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Scoring Options")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                            
                            Toggle(isOn: $allowNegativeScores) {
                                HStack {
                                    Image(systemName: allowNegativeScores ? "minus.circle.fill" : "plus.circle.fill")
                                        .foregroundColor(allowNegativeScores ? .red : .green)
                                    Text("Allow Negative Scores")
                                        .font(.system(size: 16))
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            Text("How it works:")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                    Text("Enter scores using the number keypad")
                                }
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                    Text("Track multiple players")
                                }
                                if allowNegativeScores {
                                    HStack(alignment: .top, spacing: 8) {
                                        Text("•")
                                        Text("Toggle +/- to add or subtract points")
                                    }
                                }
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                    Text("Undo mistakes with the undo button")
                                }
                            }
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white.opacity(0.5))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    Button(action: { showingPlayerSetup = true }) {
                        Text("Continue")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(20)
                            .background(gameName.isEmpty ? Color.gray : Color(red: 0.5, green: 0.3, blue: 0.7))
                            .cornerRadius(15)
                    }
                    .disabled(gameName.isEmpty)
                    .padding(.horizontal).padding(.bottom, 30)
                }
            }
            .navigationBarItems(leading: Button("Cancel") { dismiss() })
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingPlayerSetup) {
                PlayerSetupView(gameType: .custom, customGameName: gameName, allowNegativeScores: allowNegativeScores)
            }
        }
    }
}

// MARK: - Custom Game View
struct CustomGameView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var players: [Player]
    @Binding var dismissToHome: Bool
    let gameName: String
    let allowNegativeScores: Bool
    @State private var currentPlayerIndex = 0
    @State private var scoreToAdd = ""
    @State private var showingEndGameAlert = false
    @State private var showWinnerScreen = false
    @State private var isNegative = false
    @State private var lastAction: (playerIndex: Int, points: Int)?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text(gameName.uppercased())
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.5, green: 0.3, blue: 0.7))
                        .padding(.top, 10)
                    
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                                CustomGameScoreCard(
                                    player: player,
                                    isCurrentPlayer: index == currentPlayerIndex,
                                    isWinning: player.score == players.max(by: { $0.score < $1.score })?.score && player.score > 0,
                                    showSign: allowNegativeScores
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 15) {
                        Text("Current Turn: \(players[currentPlayerIndex].name)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(players[currentPlayerIndex].color)
                        
                        if allowNegativeScores {
                            HStack(spacing: 15) {
                                Button(action: { isNegative.toggle() }) {
                                    Text(isNegative ? "-" : "+")
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(width: 60, height: 60)
                                        .background(isNegative ? Color.red : Color.green)
                                        .cornerRadius(12)
                                }
                                
                                Text((isNegative ? "-" : "") + (scoreToAdd.isEmpty ? "0" : scoreToAdd))
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .foregroundColor(isNegative ? .red : players[currentPlayerIndex].color)
                                    .frame(maxWidth: .infinity).padding()
                                    .background(Color.gray.opacity(0.1)).cornerRadius(12)
                            }
                        } else {
                            Text(scoreToAdd.isEmpty ? "0" : scoreToAdd)
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(players[currentPlayerIndex].color)
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.gray.opacity(0.1)).cornerRadius(12)
                        }
                        
                        VStack(spacing: 10) {
                            ForEach(0..<3) { row in
                                HStack(spacing: 10) {
                                    ForEach(1...3, id: \.self) { col in
                                        let number = row * 3 + col
                                        Button(action: { scoreToAdd += "\(number)" }) {
                                            Text("\(number)")
                                                .font(.system(size: 28, weight: .semibold))
                                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                                .frame(maxWidth: .infinity).frame(height: 55)
                                                .background(Color.white).cornerRadius(10)
                                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                        }
                                    }
                                }
                            }
                            
                            HStack(spacing: 10) {
                                Button(action: { scoreToAdd = ""; isNegative = false }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: { scoreToAdd += "0" }) {
                                    Text("0")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: {
                                    if let score = Int(scoreToAdd) {
                                        let finalScore = (allowNegativeScores && isNegative) ? -score : score
                                        if finalScore != 0 || !allowNegativeScores {
                                            addScore(finalScore)
                                            scoreToAdd = ""
                                            isNegative = false
                                            nextTurn()
                                        }
                                    }
                                }) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(scoreToAdd.isEmpty ? Color.gray : Color(red: 0.3, green: 0.7, blue: 0.4))
                                        .cornerRadius(10)
                                }
                                .disabled(scoreToAdd.isEmpty)
                            }
                        }
                    }
                    .padding().background(Color.white).cornerRadius(20).shadow(color: .black.opacity(0.1), radius: 5)
                    .padding(.horizontal).padding(.bottom, 20)
                }
            }
            .navigationBarItems(
                leading: Button("End Game") { showingEndGameAlert = true },
                trailing: Button(action: undoLastScore) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.uturn.backward")
                        Text("Undo")
                    }
                    .foregroundColor(lastAction != nil ? .blue : .gray)
                }
                .disabled(lastAction == nil)
            )
            .navigationBarTitleDisplayMode(.inline)
            .alert("End Game?", isPresented: $showingEndGameAlert) {
                Button("Cancel", role: .cancel) { }
                Button("End Game", role: .destructive) { showWinnerScreen = true }
            } message: {
                Text("Are you sure you want to end the game?")
            }
            .fullScreenCover(isPresented: $showWinnerScreen, onDismiss: { dismiss() }) {
                WinnerView(dismissAll: $dismissToHome, players: players)
            }
            .onChange(of: dismissToHome) { newValue in
                if newValue { dismiss() }
            }
        }
    }
    
    func addScore(_ points: Int) {
        lastAction = (playerIndex: currentPlayerIndex, points: points)
        players[currentPlayerIndex].score += points
    }
    
    func nextTurn() {
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }
    
    func undoLastScore() {
        guard let action = lastAction else { return }
        players[action.playerIndex].score -= action.points
        currentPlayerIndex = action.playerIndex
        lastAction = nil
    }
}

// MARK: - Custom Game Score Card
struct CustomGameScoreCard: View {
    let player: Player
    let isCurrentPlayer: Bool
    let isWinning: Bool
    let showSign: Bool
    
    var body: some View {
        HStack {
            Circle()
                .fill(player.color)
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: isWinning ? "crown.fill" : "person.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                
                if isCurrentPlayer {
                    Text("Current Turn")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(player.color)
                }
            }
            
            Spacer()
            
            Text(showSign ? (player.score >= 0 ? "+" : "") + "\(player.score)" : "\(player.score)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(showSign && player.score < 0 ? .red : player.color)
        }
        .padding()
        .background(isCurrentPlayer ? player.color.opacity(0.15) : Color.white)
        .cornerRadius(15)
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(isCurrentPlayer ? player.color : Color.clear, lineWidth: 3))
        .shadow(color: .black.opacity(0.1), radius: 5)
    }
}

// MARK: - Winner View (Scrabble)
struct WinnerView: View {
    @Binding var dismissAll: Bool
    let players: [Player]
    @State private var showConfetti = true
    
    var winner: Player {
        players.max(by: { $0.score < $1.score }) ?? players[0]
    }
    
    var sortedPlayers: [Player] {
        players.sorted(by: { $0.score > $1.score })
    }
    
    var body: some View {
        ZStack {
            Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 80))
                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                    .shadow(color: Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.3), radius: 10)
                
                VStack(spacing: 10) {
                    Text("WINNER!")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                    
                    Text(winner.name)
                        .font(.system(size: 50, weight: .bold, design: .rounded))
                        .foregroundColor(winner.color)
                    
                    Text("\(winner.score) points")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 20).fill(Color.white).shadow(color: .black.opacity(0.1), radius: 10))
                
                VStack(spacing: 15) {
                    Text("Final Scores")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                    
                    ForEach(Array(sortedPlayers.enumerated()), id: \.element.id) { index, player in
                        HStack {
                            Text("\(index + 1).")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.gray)
                                .frame(width: 40, alignment: .leading)
                            
                            Circle().fill(player.color).frame(width: 40, height: 40)
                            
                            Text(player.name)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                            
                            Spacer()
                            
                            Text("\(player.score)")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(player.color)
                            
                            if index == 0 {
                                Image(systemName: "crown.fill")
                                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0))
                                    .font(.system(size: 24))
                            }
                        }
                        .padding()
                        .background(index == 0 ? Color(red: 1.0, green: 0.84, blue: 0.0).opacity(0.15) : Color.white)
                        .cornerRadius(12)
                    }
                }
                .padding().background(Color.white.opacity(0.5)).cornerRadius(20)
                
                Spacer()
                
                Button(action: { dismissAll = true }) {
                    Text("Back to Home")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(20)
                        .background(Color(red: 0.8, green: 0.3, blue: 0.3))
                        .cornerRadius(15)
                }
                .padding(.horizontal).padding(.bottom, 30)
            }
            .padding()
            
            if showConfetti { ConfettiView() }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                showConfetti = false
            }
        }
    }
}

// MARK: - Rummikub Game View
struct RummikubGameView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var players: [Player]
    @Binding var dismissToHome: Bool
    @State private var currentPlayerIndex = 0
    @State private var scoreToAdd = ""
    @State private var showingEndGameAlert = false
    @State private var showWinnerScreen = false
    @State private var isNegative = false
    @State private var lastAction: (playerIndex: Int, points: Int)?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(red: 0.95, green: 0.94, blue: 0.88).ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("RUMMIKUB")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.9, green: 0.5, blue: 0.2))
                        .padding(.top, 10)
                    
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(Array(players.enumerated()), id: \.element.id) { index, player in
                                RummikubScoreCard(
                                    player: player,
                                    isCurrentPlayer: index == currentPlayerIndex,
                                    isWinning: player.score == players.max(by: { $0.score < $1.score })?.score
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    VStack(spacing: 15) {
                        Text("Current Turn: \(players[currentPlayerIndex].name)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(players[currentPlayerIndex].color)
                        
                        HStack(spacing: 15) {
                            Button(action: { isNegative.toggle() }) {
                                Text(isNegative ? "-" : "+")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(width: 60, height: 60)
                                    .background(isNegative ? Color.red : Color.green)
                                    .cornerRadius(12)
                            }
                            
                            Text((isNegative ? "-" : "") + (scoreToAdd.isEmpty ? "0" : scoreToAdd))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(isNegative ? .red : players[currentPlayerIndex].color)
                                .frame(maxWidth: .infinity).padding()
                                .background(Color.gray.opacity(0.1)).cornerRadius(12)
                        }
                        
                        VStack(spacing: 10) {
                            ForEach(0..<3) { row in
                                HStack(spacing: 10) {
                                    ForEach(1...3, id: \.self) { col in
                                        let number = row * 3 + col
                                        Button(action: { scoreToAdd += "\(number)" }) {
                                            Text("\(number)")
                                                .font(.system(size: 28, weight: .semibold))
                                                .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                                .frame(maxWidth: .infinity).frame(height: 55)
                                                .background(Color.white).cornerRadius(10)
                                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                        }
                                    }
                                }
                            }
                            
                            HStack(spacing: 10) {
                                Button(action: { scoreToAdd = ""; isNegative = false }) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.red)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: { scoreToAdd += "0" }) {
                                    Text("0")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(Color.white).cornerRadius(10)
                                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.2), lineWidth: 1))
                                }
                                
                                Button(action: {
                                    if let score = Int(scoreToAdd) {
                                        let finalScore = isNegative ? -score : score
                                        addScore(finalScore)
                                        scoreToAdd = ""
                                        isNegative = false
                                        nextTurn()
                                    }
                                }) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 24, weight: .bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity).frame(height: 55)
                                        .background(scoreToAdd.isEmpty ? Color.gray : Color(red: 0.3, green: 0.7, blue: 0.4))
                                        .cornerRadius(10)
                                }
                                .disabled(scoreToAdd.isEmpty)
                            }
                        }
                        
                        Button(action: { showRoundWinnerInput() }) {
                            HStack(spacing: 8) {
                                Image(systemName: "trophy.fill").font(.system(size: 18))
                                Text("PLAYER WENT OUT").font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(LinearGradient(colors: [Color(red: 0.9, green: 0.5, blue: 0.2), Color(red: 0.7, green: 0.3, blue: 0.1)], startPoint: .leading, endPoint: .trailing))
                            .cornerRadius(12)
                            .shadow(color: Color(red: 0.9, green: 0.5, blue: 0.2).opacity(0.3), radius: 5, y: 3)
                        }
                    }
                    .padding().background(Color.white).cornerRadius(20).shadow(color: .black.opacity(0.1), radius: 5)
                    .padding(.horizontal).padding(.bottom, 20)
                }
            }
            .navigationBarItems(
                leading: Button("End Game") { showingEndGameAlert = true },
                trailing: Button(action: undoLastScore) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.uturn.backward")
                        Text("Undo")
                    }
                    .foregroundColor(lastAction != nil ? .blue : .gray)
                }
                .disabled(lastAction == nil)
            )
            .navigationBarTitleDisplayMode(.inline)
            .alert("End Game?", isPresented: $showingEndGameAlert) {
                Button("Cancel", role: .cancel) { }
                Button("End Game", role: .destructive) { showWinnerScreen = true }
            } message: {
                Text("Are you sure you want to end the game?")
            }
            .fullScreenCover(isPresented: $showWinnerScreen, onDismiss: { dismiss() }) {
                WinnerView(dismissAll: $dismissToHome, players: players)
            }
            .onChange(of: dismissToHome) { newValue in
                if newValue { dismiss() }
            }
        }
    }
    
    func addScore(_ points: Int) {
        lastAction = (playerIndex: currentPlayerIndex, points: points)
        players[currentPlayerIndex].score += points
    }
    
    func nextTurn() {
        currentPlayerIndex = (currentPlayerIndex + 1) % players.count
    }
    
    func undoLastScore() {
        guard let action = lastAction else { return }
        players[action.playerIndex].score -= action.points
        currentPlayerIndex = action.playerIndex
        lastAction = nil
    }
    
    func showRoundWinnerInput() {
        let otherPlayersTotal = players.enumerated().filter { $0.offset != currentPlayerIndex }.reduce(0) { $0 + $1.element.score }
        
        for (index, _) in players.enumerated() {
            if index == currentPlayerIndex {
                players[index].score += abs(otherPlayersTotal)
            }
        }
        
        nextTurn()
    }
}

// MARK: - Rummikub Score Card
struct RummikubScoreCard: View {
    let player: Player
    let isCurrentPlayer: Bool
    let isWinning: Bool
    
    var body: some View {
        HStack {
            Circle()
                .fill(player.color)
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: isWinning ? "crown.fill" : "person.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(player.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(red: 0.3, green: 0.2, blue: 0.1))
                
                if isCurrentPlayer {
                    Text("Current Turn")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(player.color)
                }
            }
            
            Spacer()
            
            Text("\(player.score >= 0 ? "+" : "")\(player.score)")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(player.score >= 0 ? player.color : .red)
        }
        .padding()
        .background(isCurrentPlayer ? player.color.opacity(0.15) : Color.white)
        .cornerRadius(15)
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(isCurrentPlayer ? player.color : Color.clear, lineWidth: 3))
        .shadow(color: .black.opacity(0.1), radius: 5)
    }
}
