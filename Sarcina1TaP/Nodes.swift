import Foundation


final class LanguageDetectionNode: Node {
    let id = "lang"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        let t = input.text.lowercased()
        input.language = t.contains("ă") || t.contains("ș") || t.contains("ț") ? "ro" : "en"

        print("🔤 [LanguageDetection] language =", input.language ?? "nil")

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}


final class CleanTextNode: Node {
    let id = "clean"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        guard !input.text.isEmpty else {
            let msg = "CleanTextNode: input.text este gol"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        let allowed = CharacterSet.letters.union(.whitespaces)
        let filtered = input.text.lowercased().unicodeScalars.filter { allowed.contains($0) }

        input.cleanText = String(String.UnicodeScalarView(filtered))

        print("🧹 [CleanText] cleanText =", input.cleanText ?? "nil")

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}


final class LemmatizationNode: Node {
    let id = "lemma"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        guard let clean = input.cleanText, !clean.isEmpty else {
            let msg = "LemmatizationNode: cleanText lipsește sau este gol"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        let tokens = clean.split(separator: " ").map(String.init)
        input.lemmas = tokens

        print("🧩 [Lemmatization] lemmas =", tokens)

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}


final class ClassificationNode: Node {
    let id = "classify"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        guard let lemmas = input.lemmas, !lemmas.isEmpty else {
            let msg = "ClassificationNode: lemmas lipsesc"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        if lemmas.contains("superb") || lemmas.contains("superbă") {
            input.sentiment = "Pozitiv"
            input.confidence = 0.95
        } else {
            input.sentiment = "Neutru"
            input.confidence = 0.60
        }

        print("📊 [Classification] sentiment =", input.sentiment!, "confidence =", input.confidence!)

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}


final class KeywordNode: Node {
    let id = "keywords"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        guard let lemmas = input.lemmas, !lemmas.isEmpty else {
            let msg = "KeywordNode: lemmas lipsesc"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        let stop = ["a","este","fost","in","de","la","cu"]
        input.keywords = lemmas.filter { !stop.contains($0) && $0.count > 3 }

        print("🏷 [Keywords] keywords =", input.keywords ?? [])

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}

// MARK: - Combine

final class CombineNode: Node {
    let id = "combine"
    var dependsOn: [String] = []

    func run(input: NLPContext) {
        DAGEventBus.shared.emit(.nodeStarted(id: id))

        Thread.sleep(forTimeInterval: 3.0)

        guard let sentiment = input.sentiment else {
            let msg = "CombineNode: sentiment lipsește"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        guard let keywords = input.keywords else {
            let msg = "CombineNode: keywords lipsesc"
            print("⚠️", msg)
            DAGEventBus.shared.emit(.nodeError(id: id, error: msg))
            return
        }

        print("🧪 [Combine] → sentiment = \(sentiment), keywords =", keywords)

        DAGEventBus.shared.emit(.nodeFinished(id: id))
    }
}

