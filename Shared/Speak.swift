import AppIntents
import AVFoundation

/// The speaker button. Compiled into both the app and the widget:
/// an AudioPlaybackIntent lets macOS run it inside the app so that it can make sound.
struct SpeakIntent: AudioPlaybackIntent {
    static var title: LocalizedStringResource = "Hear the word"
    static var isDiscoverable = false

    @Parameter(title: "Word") var word: String

    init() {}
    init(word: String) { self.word = word }

    @MainActor
    func perform() async throws -> some IntentResult {
        try await Pronouncer.play(word)
        return .result()
    }
}

@MainActor
enum Pronouncer {
    private static var player: AVAudioPlayer?
    private static let synthesizer = AVSpeechSynthesizer()

    static func play(_ word: String) async throws {
        guard let url = Bundle.main.url(forResource: word, withExtension: "mp3", subdirectory: "Audio") else {
            // Words you added yourself have no recording: use the Mac's British voice.
            let utterance = AVSpeechUtterance(string: word)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-GB")
            synthesizer.speak(utterance)
            try await Task.sleep(for: .seconds(2.5))
            return
        }
        let next = try AVAudioPlayer(contentsOf: url)
        player = next
        next.play()
        // Stay alive until the word has finished.
        try await Task.sleep(for: .seconds(next.duration + 0.1))
    }
}
