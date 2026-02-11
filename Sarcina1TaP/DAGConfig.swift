import Foundation

// MARK: - ENUM pentru tipurile de noduri

enum DAGNodeType: String, CaseIterable {
    case lang
    case clean
    case lemma
    case classify
    case keywords
    case combine
}

// MARK: - SPECIFICAȚIE NOD (mini-DSL)

/// Un nod descris în configurație.
/// Exemplu: NodeSpec(.lemma, dependsOn: [.clean])
struct NodeSpec {
    let type: DAGNodeType
    let dependsOn: [DAGNodeType]

    init(_ type: DAGNodeType, dependsOn: [DAGNodeType] = []) {
        self.type = type
        self.dependsOn = dependsOn
    }
}

// MARK: - PROTOCOL FACTORY

protocol NodeFactory {
    func makeNode(id: DAGNodeType) -> Node
}

// MARK: - IMPLEMENTARE DEFAULT FACTORY

final class DefaultNodeFactory: NodeFactory {

    func makeNode(id type: DAGNodeType) -> Node {
        switch type {

        case .lang:
            return LanguageDetectionNode()

        case .clean:
            return CleanTextNode()

        case .lemma:
            return LemmatizationNode()

        case .classify:
            return ClassificationNode()

        case .keywords:
            return KeywordNode()

        case .combine:
            return CombineNode()
        }
    }
}

// MARK: - BUILDER (NodeSpec → Node)

func buildNodes(from specs: [NodeSpec], factory: NodeFactory) -> [Node] {
    return specs.map { spec in
        var node = factory.makeNode(id: spec.type)
        node.dependsOn = spec.dependsOn.map { $0.rawValue }
        return node
    }
}
