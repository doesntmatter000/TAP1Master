import Foundation

final class NLPContext {
    var text: String
    var language: String?
    var cleanText: String?
    var lemmas: [String]?
    var sentiment: String?
    var confidence: Double?
    var keywords: [String]?

    init(text: String) {
        self.text = text
    }
}


protocol Node {
    var id: String { get }
    var dependsOn: [String] { get set }
    func run(input: NLPContext)
}
