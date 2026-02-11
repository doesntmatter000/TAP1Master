import Foundation

// MARK: - EXECUTOR DAG

func executeNLPDAG(_ nodes: [Node], inputText: String) {
    DAGEventBus.shared.subscribe { event in
        switch event {
        case .nodeStarted(let id):
            print("[EVENT] Node STARTED:", id)
        case .nodeFinished(let id):
            print("[EVENT] Node FINISHED:", id)
        case .nodeError(let id, let error):
            print("[EVENT] Node ERROR:", id, "→", error)
        }
    }

    let context = NLPContext(text: inputText)

    var indegree: [String: Int] = [:]
    for n in nodes { indegree[n.id] = 0 }

    for n in nodes {
        for _ in n.dependsOn {
            indegree[n.id, default: 0] += 1
        }
    }

    var queue = indegree
        .filter { $0.value == 0 }
        .map { $0.key }

    let idToNode = Dictionary(uniqueKeysWithValues: nodes.map { ($0.id, $0) })

    while !queue.isEmpty {
        let layerNodes = queue
        queue.removeAll()

        print("\n🌐=== New Layer: \(layerNodes) ===")

        let group = DispatchGroup()

        for id in layerNodes {
            guard let node = idToNode[id] else { continue }

            group.enter()
            DispatchQueue.global().async {
                node.run(input: context)
                group.leave()
            }
        }

        group.wait()

        for node in nodes {
            for dep in layerNodes {
                if node.dependsOn.contains(dep) {
                    indegree[node.id, default: 0] -= 1
                    if indegree[node.id] == 0 {
                        queue.append(node.id)
                    }
                }
            }
        }
    }

    print("\n=== OUTPUT FINAL ===")
    print("text      :", context.text)
    print("language  :", context.language ?? "nil")
    print("cleanText :", context.cleanText ?? "nil")
    print("lemmas    :", context.lemmas ?? [])
    print("sentiment :", context.sentiment ?? "nil")
    print("confidence:", context.confidence ?? 0.0)
    print("keywords  :", context.keywords ?? [])
}
