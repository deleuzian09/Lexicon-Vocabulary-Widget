import Foundation

/// One entry of Words.json. To add a word, copy an entry in that file and edit it.
struct Word: Decodable {
    let word: String
    let part: String            // "adjective", "noun" or "verb"
    let family: String          // near-synonyms that never appear as rival answers ("-" means none)
    let theme: String           // words of the same theme make harder wrong answers ("-" means none)
    let avoid: [String]         // other near-synonyms
    let definition: String
    let example: String
    let say: String             // how to pronounce it
}

let allWords: [Word] = {
    guard let url = Bundle.main.url(forResource: "Words", withExtension: "json"),
          let data = try? Data(contentsOf: url),
          let words = try? JSONDecoder().decode([Word].self, from: data)
    else { fatalError("Words.json is missing or has a typing mistake in it") }
    return words
}()
