import SwiftUI

/// macOS only allows widgets that ship inside an app. This small window is that app.
@main
struct LexiconApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 16) {
                Text("THE_LEXICON")
                    .font(Theme.mono(24, .bold))
                    .tracking(3)
                    .foregroundStyle(Theme.neon)
                Text("Your widget is installed.")
                    .font(.custom("Baskerville-Italic", size: 17))
                VStack(alignment: .leading, spacing: 10) {
                    Text("1.  Right-click your desktop and choose Edit Widgets.")
                    Text("2.  Search for Lexicon and drag it onto the desktop.")
                    Text("3.  If your Mac tints widgets, the Lexicon takes your tint. For its own colours, see the README.")
                }
                .font(.custom("Baskerville", size: 15))
                .fixedSize(horizontal: false, vertical: true)
                Text("You may close this window.")
                    .font(.custom("Baskerville-Italic", size: 13))
                    .opacity(0.7)
            }
            .padding(32)
            .frame(width: 420)
            .foregroundStyle(Theme.white)
            .background(Theme.background)
        }
        .windowResizability(.contentSize)
    }
}
