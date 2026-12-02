import Foundation

struct Discovery: Identifiable, Hashable {
    let id: String
    let name: String
    let note: String
    let depth: Int
    let reward: Int

    static let catalog = [
        Discovery(id: "eel-garden", name: "Eel garden", note: "A whole forest moving as one.", depth: 50, reward: 12),
        Discovery(id: "glass-sponge", name: "Glass sponge", note: "A living lattice older than empires.", depth: 125, reward: 16),
        Discovery(id: "dumpling-squid", name: "Dumbo octopus", note: "Drifting through the dark without a sound.", depth: 225, reward: 18),
        Discovery(id: "chimney", name: "Black smoker", note: "A hydrothermal vent, warm in a frozen sea.", depth: 350, reward: 22),
        Discovery(id: "vampire-squid", name: "Vampire squid", note: "Its cloak catches the beam, then vanishes.", depth: 500, reward: 25),
        Discovery(id: "wreck", name: "The old wreck", note: "A signal from a ship long forgotten.", depth: 700, reward: 30),
        Discovery(id: "vent-fields", name: "Vent fields", note: "Life thriving where sunlight never reached.", depth: 900, reward: 34),
        Discovery(id: "snailfish", name: "Hadal snailfish", note: "A pale silhouette at the edge of pressure.", depth: 1_200, reward: 40),
        Discovery(id: "amphipod", name: "Giant amphipod", note: "A visitor from the bottom of the world.", depth: 1_500, reward: 46),
        Discovery(id: "trench", name: "Trench floor", note: "The seafloor. The deepest known silence.", depth: 2_000, reward: 60)
    ]
}
