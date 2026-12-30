import Foundation

/// Everything the widget remembers between clicks.
struct Game: Codable {
    var queue: [Int]          // word indices still to be asked; the first is the current one
    var options: [Int]        // the four answers on screen
    var chosen: Int?          // position in `options`, nil until answered
    var round = 0
    var correct = 0
    var answered = 0
    var streak = 0
    var best = 0
    var known: Int?           // how many words there were when this game was last saved

    var answerIndex: Int { queue[0] }
    var answer: Word { allWords[answerIndex] }
    var wasRight: Bool { chosen.map { options[$0] == answerIndex } ?? false }

    static func new() -> Game {
        let queue = Array(allWords.indices).shuffled()
        return Game(queue: queue, options: choices(for: queue[0]), known: allWords.count)
    }

    /// Three wrong answers of the same part of speech, none of them a near-synonym.
    static func choices(for answer: Int) -> [Int] {
        let target = allWords[answer]
        let pool = allWords.indices.shuffled().filter {
            $0 != answer && allWords[$0].part == target.part && !target.avoid.contains(allWords[$0].word)
        }
        // Up to two wrong answers share the theme, so the choice is not too easy.
        let near = target.theme == "-" ? [] : Array(pool.filter { allWords[$0].theme == target.theme }.prefix(2))
        var picked = [answer]
        for i in near + pool where picked.count < 4 {
            let word = allWords[i]
            let clashes = picked.contains { j in
                i == j || allWords[j].avoid.contains(word.word)
                    || (word.family != "-" && allWords[j].family == word.family)
            }
            if !clashes { picked.append(i) }
        }
        return picked.shuffled()
    }

    mutating func choose(_ position: Int) {
        guard chosen == nil, options.indices.contains(position) else { return }
        chosen = position
        answered += 1
        if wasRight {
            correct += 1
            streak += 1
            best = max(best, streak)
        } else {
            streak = 0
        }
    }

    mutating func advance() {
        guard chosen != nil else { return }
        let finished = queue.removeFirst()
        // No word is asked twice until every one of them has been asked.
        if queue.isEmpty { queue = Array(allWords.indices).filter { $0 != finished }.shuffled() }
        options = Game.choices(for: queue[0])
        chosen = nil
        round += 1
    }

    /// Words added since the last save go to random places among those still to be asked.
    /// (New words are always added at the end of Words.json, so old numbers stay right.)
    mutating func takeInNewWords() -> Bool {
        let before = known ?? 1199   // the first edition had 1,199 words and did not record it
        guard allWords.count > before else { return false }
        for i in before..<allWords.count {
            queue.insert(i, at: Int.random(in: 1...queue.count))
        }
        known = allWords.count
        return true
    }

    // MARK: Saving

    private static let key = "lexicon.game.v2"

    static func load() -> Game {
        if let data = UserDefaults.standard.data(forKey: key),
           var game = try? JSONDecoder().decode(Game.self, from: data),
           !game.queue.isEmpty, game.options.count == 4,
           (game.queue + game.options).allSatisfy(allWords.indices.contains) {
            if game.takeInNewWords() { game.save() }
            return game
        }
        let game = Game.new()
        game.save()
        return game
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Game.key)
        }
    }
}
