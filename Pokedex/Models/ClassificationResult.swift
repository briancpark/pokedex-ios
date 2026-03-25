import UIKit

struct ClassificationResult: Identifiable {
    let id = UUID()
    let pokemonName: String
    let confidence: Float
    let generation: Int
    let image: UIImage
    let timestamp: Date

    var regionName: String {
        let regions = [1: "Kanto", 2: "Johto", 3: "Hoenn", 4: "Sinnoh",
                       5: "Unova", 6: "Kalos", 7: "Alola", 8: "Galar"]
        return regions[generation] ?? "Unknown"
    }
}
