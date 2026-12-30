import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Clicks

struct AnswerIntent: AppIntent {
    static var title: LocalizedStringResource = "Choose a word"
    static var isDiscoverable = false

    @Parameter(title: "Choice") var choice: Int
    @Parameter(title: "Round") var round: Int

    init() {}
    init(choice: Int, round: Int) {
        self.choice = choice
        self.round = round
    }

    func perform() async throws -> some IntentResult {
        var game = Game.load()
        if game.round == round {   // ignore a second click on a stale screen
            game.choose(choice)
            game.save()
        }
        return .result()
    }
}

struct NextWordIntent: AppIntent {
    static var title: LocalizedStringResource = "Next word"
    static var isDiscoverable = false

    @Parameter(title: "Round") var round: Int

    init() {}
    init(round: Int) { self.round = round }

    func perform() async throws -> some IntentResult {
        var game = Game.load()
        if game.round == round {
            game.advance()
            game.save()
        }
        return .result()
    }
}

// MARK: - Timeline

struct GameEntry: TimelineEntry {
    let date: Date
    let game: Game
}

struct GameProvider: TimelineProvider {
    func placeholder(in context: Context) -> GameEntry {
        GameEntry(date: .now, game: .new())
    }

    func getSnapshot(in context: Context, completion: @escaping (GameEntry) -> Void) {
        completion(GameEntry(date: .now, game: .load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GameEntry>) -> Void) {
        // The screen only changes when you click, so there is nothing to schedule.
        completion(Timeline(entries: [GameEntry(date: .now, game: .load())], policy: .never))
    }
}

// MARK: - View

struct LexiconView: View {
    let game: Game

    // When macOS tints or fades widgets it keeps only how see-through each thing is,
    // so solid fills would swallow the words on top of them. Use thin fills then.
    @Environment(\.widgetRenderingMode) private var renderingMode
    private var fullColour: Bool { renderingMode == .fullColor }

    var body: some View {
        VStack(spacing: 8) {
            header
            Rule()
            clue.frame(maxWidth: .infinity, maxHeight: .infinity)
            VStack(spacing: 5) {
                ForEach(0..<4, id: \.self) { option($0) }
            }
            footer.frame(height: 26)
        }
        .foregroundStyle(Theme.white)
        .background { CircuitTraces().padding(-12).opacity(fullColour ? 0.8 : 0.45) }
    }

    private var header: some View {
        HStack {
            Text("THE_LEXICON")
                .font(Theme.mono(14, .bold))
                .tracking(2)
                .widgetAccentable()
            Spacer()
            Text("STREAK \(game.streak)")
                .font(Theme.mono(11, .medium))
        }
        .foregroundStyle(Theme.neon)
    }

    @ViewBuilder private var clue: some View {
        if game.chosen == nil {
            VStack(spacing: 4) {
                Text("> " + game.answer.part.uppercased())
                    .font(Theme.mono(10, .medium))
                    .foregroundStyle(Theme.ember)
                Text(game.answer.definition)
                    .font(.custom("Baskerville", size: 17))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
            }
        } else {
            VStack(spacing: 3) {
                Button(intent: SpeakIntent(word: game.answer.word)) {
                    HStack(spacing: 8) {
                        Text(game.answer.word)
                            .font(.custom("Didot-Bold", size: 22))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 14))
                    }
                    .foregroundStyle(Theme.neon)
                    .widgetAccentable()
                }
                .buttonStyle(.plain)
                Text("[ " + game.answer.say + " ]")
                    .font(Theme.mono(11))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .opacity(0.75)
                Text(game.answer.example)
                    .font(.custom("Baskerville-Italic", size: 14))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    private func option(_ position: Int) -> some View {
        let isAnswer = game.options[position] == game.answerIndex
        let isChosen = game.chosen == position
        let revealed = game.chosen != nil
        let right = revealed && isAnswer
        let wrong = isChosen && !isAnswer

        var fill = Theme.plate.opacity(0.85)
        if right { fill = Theme.lit } else if wrong { fill = Theme.black }
        if !fullColour { fill = Color.white.opacity(right ? 0.30 : 0.08) }

        return Button(intent: AnswerIntent(choice: position, round: game.round)) {
            Text(allWords[game.options[position]].word)
                .font(.custom("Didot", size: 15))
                .strikethrough(wrong)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .frame(height: 29)
                .overlay(alignment: .leading) {
                    Text("0\(position + 1)")
                        .font(Theme.mono(9))
                        .foregroundStyle(Theme.ember)
                        .padding(.leading, 9)
                }
                .overlay(alignment: .trailing) {
                    Text(right ? "✓" : wrong ? "✗" : "")
                        .font(Theme.mono(12, .bold))
                        .padding(.trailing, 10)
                }
                .background(fill, in: Chamfer())
                .overlay(Chamfer().strokeBorder(Theme.neon.opacity(right ? 1 : 0.6), lineWidth: right ? 1.6 : 0.8))
                .opacity(revealed && !right && !wrong ? 0.4 : 1)
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        HStack {
            if game.chosen == nil {
                Text("\(game.correct)/\(game.answered) CORRECT")
                Spacer()
                Text("BEST \(game.best)")
            } else {
                Text(game.wasRight ? "ACCESS GRANTED" : "ACCESS DENIED")
                    .foregroundStyle(Theme.ember)
                Spacer()
                Button(intent: NextWordIntent(round: game.round)) {
                    Text("NEXT >>")
                        .font(Theme.mono(12, .bold))
                        .foregroundStyle(fullColour ? Theme.black : Theme.white)
                        .padding(.horizontal, 14)
                        .frame(height: 24)
                        .background(fullColour ? Theme.neon : Color.white.opacity(0.22), in: Chamfer(cut: 6))
                }
                .buttonStyle(.plain)
            }
        }
        .font(Theme.mono(11))
    }
}

struct Rule: View {
    var body: some View {
        HStack(spacing: 4) {
            Rectangle().frame(width: 36, height: 2)
            Rectangle().frame(height: 0.8)
            Circle().frame(width: 4, height: 4)
        }
        .foregroundStyle(Theme.neon.opacity(0.8))
    }
}

// MARK: - Widget

struct LexiconWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LexiconWidget", provider: GameProvider()) { entry in
            LexiconView(game: entry.game)
                .containerBackground(for: .widget) { Theme.background }
        }
        .configurationDisplayName("The Lexicon")
        .description("Match a learned word to its definition.")
        .supportedFamilies([.systemLarge])
    }
}

@main
struct LexiconWidgets: WidgetBundle {
    var body: some Widget { LexiconWidget() }
}
