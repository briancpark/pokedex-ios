import CoreML
import CoreImage
import UIKit

/// Runs CoreML ViT models for Pokemon classification across all loaded generations.
/// Uses pointer-based MLMultiArray access for fast preprocessing.
@MainActor
final class ClassificationService {
    private var models: [(gen: Int, model: MLModel, classNames: [String])] = []
    private var isLoaded = false

    // Reusable MLMultiArray to avoid repeated allocation
    private var inputArray: MLMultiArray?

    /// Load all CoreML models from the app bundle.
    func loadModels(enabledGens: Set<Int>) {
        models.removeAll()

        for gen in 1...8 {
            guard enabledGens.contains(gen) else { continue }

            let modelName = "pokedex_gen\(gen)"
            guard let url = Bundle.main.url(forResource: modelName, withExtension: "mlmodelc") else {
                print("[CoreML] Model not found in bundle: \(modelName)")
                continue
            }

            do {
                let config = MLModelConfiguration()
                config.computeUnits = .cpuAndGPU  // Avoid ANE — "Unknown aneSubType" on iPhone Air
                let model = try MLModel(contentsOf: url, configuration: config)

                let userMeta = model.modelDescription.metadata[.init(rawValue: "MLModelCreatorDefinedKey")] as? [String: String]
                let classesStr = userMeta?["classes"] ?? ""
                var classNames = classesStr.components(separatedBy: ",")

                // Gen 1 was converted without dataset available — metadata has indices instead of names.
                // Use the known alphabetical class order from ImageFolder.
                if gen == 1 && !classNames.isEmpty && classNames[0] == "0" {
                    classNames = Self.gen1ClassNames
                }

                models.append((gen: gen, model: model, classNames: classNames))
                print("[CoreML] Loaded Gen \(gen): \(classNames.count) classes")
            } catch {
                print("[CoreML] Failed to load Gen \(gen): \(error)")
            }
        }

        // Pre-allocate reusable input buffer
        inputArray = try? MLMultiArray(shape: [1, 3, 224, 224], dataType: .float32)

        isLoaded = true
    }

    /// Classify an image across all loaded generation models.
    func classify(image: UIImage) -> ClassificationResult? {
        guard isLoaded, !models.isEmpty else {
            print("[CoreML] Models not loaded")
            return nil
        }

        guard let inputArray, fillInputArray(from: image, into: inputArray) else {
            print("[CoreML] Failed to preprocess image")
            return nil
        }

        var bestName = ""
        var bestConf: Float = 0
        var bestGen = 0

        for (gen, model, classNames) in models {
            do {
                let input = try MLDictionaryFeatureProvider(dictionary: ["image": inputArray])
                let output = try model.prediction(from: input)

                guard let scores = output.featureValue(for: "scores")?.multiArrayValue else {
                    continue
                }

                let count = scores.count
                let ptr = scores.dataPointer.bindMemory(to: Float.self, capacity: count)

                var maxIdx = 0
                var maxVal: Float = -.infinity
                for i in 0..<count {
                    if ptr[i] > maxVal {
                        maxVal = ptr[i]
                        maxIdx = i
                    }
                }

                // Softmax confidence
                var sumExp: Float = 0
                for i in 0..<count {
                    sumExp += exp(ptr[i] - maxVal)
                }
                let confidence = 1.0 / sumExp

                let name: String
                if maxIdx < classNames.count && !classNames[maxIdx].isEmpty {
                    name = classNames[maxIdx]
                } else {
                    name = "class_\(maxIdx)"
                }

                print("[CoreML] Gen \(gen): \(name) (\(String(format: "%.1f", confidence * 100))%)")

                if confidence > bestConf {
                    bestConf = confidence
                    bestName = name
                    bestGen = gen
                }
            } catch {
                print("[CoreML] Gen \(gen) inference error: \(error)")
            }
        }

        guard bestConf > 0 else { return nil }

        return ClassificationResult(
            pokemonName: bestName,
            confidence: bestConf,
            generation: bestGen,
            image: image,
            timestamp: Date()
        )
    }

    /// Preprocessing: resize to 224x224, normalize with ImageNet stats, write to MLMultiArray.
    /// Uses native iOS BGRA pixel format (premultipliedFirst + byteOrder32Little) for reliability.
    /// Uses MLMultiArray subscripts for guaranteed correct indexing.
    private func fillInputArray(from image: UIImage, into array: MLMultiArray) -> Bool {
        let size = 224

        // Step 1: Resize via UIGraphics (handles UIImage orientation, top-left origin)
        UIGraphicsBeginImageContextWithOptions(CGSize(width: size, height: size), true, 1.0)
        image.draw(in: CGRect(x: 0, y: 0, width: size, height: size))
        guard let resized = UIGraphicsGetImageFromCurrentImageContext(),
              let cgImage = resized.cgImage else {
            UIGraphicsEndImageContext()
            return false
        }
        UIGraphicsEndImageContext()

        // Step 2: Draw into CGContext with KNOWN native iOS format (BGRA)
        let bytesPerRow = size * 4
        var rawData = [UInt8](repeating: 0, count: size * size * 4)
        guard let ctx = CGContext(
            data: &rawData,
            width: size, height: size,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else {
            print("[CoreML] CGContext creation failed!")
            return false
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: size, height: size))

        // Step 3: BGRA byte layout → offset 0=B, 1=G, 2=R, 3=A
        let mean: [Float] = [0.485, 0.456, 0.406]
        let std: [Float] = [0.229, 0.224, 0.225]

        // Debug: print first pixel and MLMultiArray info
        let b0 = rawData[0], g0 = rawData[1], r0 = rawData[2], a0 = rawData[3]
        print("[CoreML] First pixel BGRA: B=\(b0) G=\(g0) R=\(r0) A=\(a0)")
        print("[CoreML] MLMultiArray shape=\(array.shape), strides=\(array.strides)")

        // Step 4: Write to MLMultiArray using subscript (guaranteed correct)
        for y in 0..<size {
            for x in 0..<size {
                let offset = (y * size + x) * 4
                let b = Float(rawData[offset]) / 255.0
                let g = Float(rawData[offset + 1]) / 255.0
                let r = Float(rawData[offset + 2]) / 255.0

                array[[0, 0, y, x] as [NSNumber]] = NSNumber(value: (r - mean[0]) / std[0])
                array[[0, 1, y, x] as [NSNumber]] = NSNumber(value: (g - mean[1]) / std[1])
                array[[0, 2, y, x] as [NSNumber]] = NSNumber(value: (b - mean[2]) / std[2])
            }
        }

        return true
    }

    // Gen 1 class names in alphabetical order (matches ImageFolder index ordering from Kaggle dataset).
    // The CoreML model metadata has numeric indices because the dataset wasn't available during conversion.
    private static let gen1ClassNames = [
        "abra", "aerodactyl", "alakazam", "arbok", "arcanine", "articuno",
        "beedrill", "bellsprout", "blastoise", "bulbasaur", "butterfree",
        "caterpie", "chansey", "charizard", "charmander", "charmeleon",
        "clefable", "clefairy", "cloyster", "cubone", "dewgong", "diglett",
        "ditto", "dodrio", "doduo", "dragonair", "dragonite", "dratini",
        "drowzee", "dugtrio", "eevee", "ekans", "electabuzz", "electrode",
        "exeggcute", "exeggutor", "farfetchd", "fearow", "flareon",
        "gastly", "gengar", "geodude", "gloom", "golbat", "goldeen",
        "golduck", "golem", "graveler", "grimer", "growlithe", "gyarados",
        "haunter", "hitmonchan", "hitmonlee", "horsea", "hypno", "ivysaur",
        "jigglypuff", "jolteon", "jynx", "kabuto", "kabutops", "kadabra",
        "kakuna", "kangaskhan", "kingler", "koffing", "krabby", "lapras",
        "lickitung", "machamp", "machoke", "machop", "magikarp", "magmar",
        "magnemite", "magneton", "mankey", "marowak", "meowth", "metapod",
        "mew", "mewtwo", "moltres", "mrmime", "muk", "nidoking",
        "nidoqueen", "nidorina", "nidorino", "ninetales", "oddish",
        "omanyte", "omastar", "onix", "paras", "parasect", "persian",
        "pidgeot", "pidgeotto", "pidgey", "pikachu", "pinsir", "poliwag",
        "poliwhirl", "poliwrath", "ponyta", "porygon", "primeape",
        "psyduck", "raichu", "rapidash", "raticate", "rattata", "rhydon",
        "rhyhorn", "sandshrew", "sandslash", "scyther", "seadra", "seaking",
        "seel", "shellder", "slowbro", "slowpoke", "snorlax", "spearow",
        "squirtle", "starmie", "staryu", "tangela", "tauros", "tentacool",
        "tentacruel", "vaporeon", "venomoth", "venonat", "venusaur",
        "victreebel", "vileplume", "voltorb", "vulpix", "wartortle",
        "weedle", "weepinbell", "weezing", "wigglytuff", "zapdos", "zubat"
    ]
}

// Map UIImage.Orientation → CGImagePropertyOrientation for CIImage
extension CGImagePropertyOrientation {
    init(_ uiOrientation: UIImage.Orientation) {
        switch uiOrientation {
        case .up:            self = .up
        case .upMirrored:    self = .upMirrored
        case .down:          self = .down
        case .downMirrored:  self = .downMirrored
        case .left:          self = .left
        case .leftMirrored:  self = .leftMirrored
        case .right:         self = .right
        case .rightMirrored: self = .rightMirrored
        @unknown default:    self = .up
        }
    }
}
