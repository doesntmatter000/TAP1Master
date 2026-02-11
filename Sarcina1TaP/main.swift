import Foundation

print("Introdu textul pentru analiza NLP:")
let userInput = readLine() ?? ""

let selectedNodes: [NodeSpec] = [
    NodeSpec(.lemma, dependsOn: [.lang]),
    NodeSpec(.classify, dependsOn: [.lemma]),
    NodeSpec(.keywords, dependsOn: [.lemma]),
    NodeSpec(.combine, dependsOn: [.keywords, .classify]),
    NodeSpec(.lang, dependsOn: [.clean]),
    NodeSpec(.clean)
]

let factory = DefaultNodeFactory()
let dagNodes = buildNodes(from: selectedNodes, factory: factory)

executeNLPDAG(dagNodes, inputText: userInput)
