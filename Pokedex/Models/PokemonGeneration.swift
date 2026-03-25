import Foundation

/// All 8 Pokemon generations with their species lists.
/// These match the class names used by the CoreML ViT models.
enum PokemonGeneration: Int, CaseIterable, Identifiable {
    case gen1 = 1, gen2, gen3, gen4, gen5, gen6, gen7, gen8

    var id: Int { rawValue }
    var number: Int { rawValue }

    var regionName: String {
        switch self {
        case .gen1: "Kanto"
        case .gen2: "Johto"
        case .gen3: "Hoenn"
        case .gen4: "Sinnoh"
        case .gen5: "Unova"
        case .gen6: "Kalos"
        case .gen7: "Alola"
        case .gen8: "Galar"
        }
    }

    // Species lists per generation (matching CoreML model class names)
    var species: [String] {
        switch self {
        case .gen1: Self.gen1Species
        case .gen2: Self.gen2Species
        case .gen3: Self.gen3Species
        case .gen4: Self.gen4Species
        case .gen5: Self.gen5Species
        case .gen6: Self.gen6Species
        case .gen7: Self.gen7Species
        case .gen8: Self.gen8Species
        }
    }

    // MARK: - Gen 1 (149 species in training set)
    static let gen1Species = [
        "abra", "aerodactyl", "alakazam", "arbok", "arcanine", "articuno",
        "beedrill", "bellsprout", "blastoise", "bulbasaur", "butterfree",
        "caterpie", "chansey", "charizard", "charmander", "charmeleon",
        "clefable", "clefairy", "cloyster", "cubone", "dewgong", "diglett",
        "ditto", "dodrio", "doduo", "dragonair", "dragonite", "dratini",
        "drowzee", "dugtrio", "eevee", "ekans", "electabuzz", "electrode",
        "exeggutor", "exeggcute", "farfetchd", "fearow", "flareon",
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

    // MARK: - Gen 2 (100 species)
    static let gen2Species = [
        "aipom", "ampharos", "ariados", "azumarill", "bayleef", "bellossom",
        "blissey", "celebi", "chikorita", "chinchou", "cleffa", "corsola",
        "crobat", "croconaw", "cyndaquil", "delibird", "donphan", "dunsparce",
        "elekid", "entei", "espeon", "feraligatr", "flaaffy", "forretress",
        "furret", "girafarig", "gligar", "granbull", "heracross",
        "hitmontop", "ho-oh", "hoothoot", "hoppip", "houndoom", "houndour",
        "igglybuff", "jumpluff", "kingdra", "lanturn", "larvitar", "ledian",
        "ledyba", "lugia", "magby", "magcargo", "mantine", "mareep",
        "marill", "meganium", "miltank", "misdreavus", "murkrow", "natu",
        "noctowl", "octillery", "phanpy", "pichu", "piloswine", "pineco",
        "politoed", "porygon2", "pupitar", "quagsire", "quilava", "qwilfish",
        "raikou", "remoraid", "scizor", "sentret", "shuckle", "skarmory",
        "skiploom", "slowking", "slugma", "smeargle", "smoochum", "sneasel",
        "snubbull", "spinarak", "stantler", "steelix", "sudowoodo",
        "suicune", "sunflora", "sunkern", "swinub", "teddiursa", "togepi",
        "togetic", "totodile", "typhlosion", "tyranitar", "tyrogue",
        "umbreon", "unown", "ursaring", "wobbuffet", "wooper", "xatu",
        "yanma"
    ]

    // MARK: - Gen 3 (135 species)
    static let gen3Species = [
        "absol", "aggron", "altaria", "anorith", "armaldo", "aron",
        "azurill", "baltoy", "banette", "barboach", "beautifly", "beldum",
        "blaziken", "breloom", "cacnea", "cacturne", "camerupt", "cascoon",
        "castform", "chimecho", "clamperl", "claydol", "combusken",
        "corphish", "crawdaunt", "dusclops", "duskull", "dustox",
        "electrike", "exploud", "feebas", "flygon", "gardevoir", "glalie",
        "gorebyss", "groudon", "grovyle", "grumpig", "gulpin", "hariyama",
        "huntail", "illumise", "jirachi", "kecleon", "kirlia", "kyogre",
        "lairon", "latias", "latios", "lileep", "linoone", "lombre",
        "lotad", "loudred", "ludicolo", "lunatone", "luvdisc", "makuhita",
        "manectric", "marshtomp", "masquerain", "mawile", "medicham",
        "meditite", "metagross", "metang", "milotic", "minun", "mudkip",
        "nincada", "ninjask", "nosepass", "numel", "nuzleaf", "pelipper",
        "plusle", "poochyena", "ralts", "rayquaza", "regice", "regirock",
        "registeel", "relicanth", "roselia", "sableye", "salamence",
        "sceptile", "sealeo", "seedot", "seviper", "sharpedo", "shedinja",
        "shelgon", "shroomish", "shuppet", "silcoon", "skitty", "slaking",
        "slakoth", "snorunt", "solrock", "spheal", "spinda", "spoink",
        "surskit", "swablu", "swalot", "swampert", "swellow", "taillow",
        "torchic", "torkoal", "trapinch", "treecko", "tropius", "vibrava",
        "vigoroth", "volbeat", "wailmer", "wailord", "walrein", "whiscash",
        "whismur", "wingull", "wurmple", "wynaut", "zangoose", "zigzagoon"
    ]

    // MARK: - Gen 4 (107 species)
    static let gen4Species = [
        "abomasnow", "ambipom", "arceus", "bastiodon", "bibarel",
        "bidoof", "bonsly", "bronzong", "bronzor", "budew", "buizel",
        "bunearychatot", "cherrim", "cherubi", "chimchar", "chingling",
        "combee", "cranidos", "cresselia", "croagunk", "darkrai",
        "dialga", "drapion", "drifblim", "drifloon", "dusknoir",
        "electivire", "empoleon", "finneon", "floatzel", "froslass",
        "gabite", "gallade", "garchomp", "gible", "giratina", "glaceon",
        "glameow", "gliscor", "grotle", "happiny", "heatran", "hippopotas",
        "hippowdon", "honchkrow", "infernape", "kricketot", "kricketune",
        "leafeon", "lickilicky", "lopunny", "lucario", "lumineon",
        "luxio", "luxray", "magmortar", "magnezone", "mamoswine",
        "manaphy", "mantyke", "mesprit", "mismagius", "monferno",
        "mothim", "munchlax", "pachirisu", "palkia", "phione",
        "piplup", "porygon-z", "prinplup", "probopass", "purugly",
        "rampardos", "regigigas", "rhyperior", "riolu", "roserade",
        "rotom", "shaymin", "shellos", "shieldon", "shinx", "skorupi",
        "skuntank", "snover", "spiritomb", "staraptor", "staravia",
        "starly", "stunky", "tangrowth", "togekiss", "torterra",
        "toxicroak", "turtwig", "uxie", "vespiquen", "weavile",
        "wormadam", "yanmega"
    ]

    // MARK: - Gen 5 (156 species)
    static let gen5Species = [
        "accelgor", "alomomola", "amoonguss", "archeops", "archen",
        "audino", "axew", "basculin", "beartic", "beheeyem", "bisharp",
        "blitzle", "boldore", "bouffalant", "braviary", "carracosta",
        "chandelure", "cinccino", "cobalion", "cofagrigus", "conkeldurr",
        "cottonee", "crustle", "cryogonal", "cubchoo", "darmanitan",
        "darumaka", "deerling", "deino", "dewott", "drilbur", "druddigon",
        "ducklett", "duosion", "durant", "dwebble", "eelektrik",
        "eelektross", "elgyem", "emboar", "emolga", "escavalier",
        "excadrill", "ferroseed", "ferrothorn", "foongus", "fraxure",
        "frillish", "galvantula", "garbodor", "genesect", "gigalith",
        "golett", "golurk", "gothita", "gothitelle", "gothorita",
        "gurdurr", "haxorus", "heatmor", "herdier", "hydreigon",
        "jellicent", "joltik", "karrablast", "keldeo", "klang", "klink",
        "klinklang", "krokorok", "krookodile", "kyurem", "lampent",
        "landorus", "larvesta", "leavanny", "liepard", "lilligant",
        "lillipup", "litwick", "mandibuzz", "maractus", "meloetta",
        "mienfoo", "mienshao", "minccino", "musharna", "munna", "oshawott",
        "palpitoad", "panpour", "pansage", "pansear", "patrat",
        "pawniard", "petilil", "pidove", "pignite", "purrloin",
        "reshiram", "reuniclus", "roggenrola", "rufflet", "samurott",
        "sandile", "sawk", "sawsbuck", "scolipede", "scrafty", "scraggy",
        "seismitoad", "serperior", "servine", "sewaddle", "sigilyph",
        "simipour", "simisage", "simisear", "snivy", "solosis",
        "stoutland", "stunfisk", "swadloon", "swanna", "swoobat",
        "tepig", "terrakion", "throh", "thundurus", "timburr", "tirtouga",
        "tornadus", "tranquill", "trubbish", "tympole", "tynamo",
        "unfezant", "vanillish", "vanillite", "vanilluxe", "venipede",
        "victini", "virizion", "volcarona", "vullaby", "watchog",
        "whimsicott", "whirlipede", "woobat", "zebstrika", "zekrom",
        "zoroark", "zorua", "zweilous"
    ]

    // MARK: - Gen 6 (71 species)
    static let gen6Species = [
        "aegislash", "amaura", "aromatisse", "aurorus", "avalugg",
        "barbaracle", "bergmite", "binacle", "braixen", "bunnelby",
        "carbink", "chesnaught", "chespin", "clauncher", "clawitzer",
        "dedenne", "delphox", "diancie", "diggersby", "doublade",
        "dragalge", "espurr", "fennekin", "flabebe", "fletchinder",
        "fletchling", "floette", "florges", "froakie", "frogadier",
        "furfrou", "gogoat", "goodra", "goomy", "gourgeist", "greninja",
        "hawlucha", "heliolisk", "helioptile", "honedge", "hoopa",
        "inkay", "klefki", "litleo", "malamar", "meowstic", "noibat",
        "noivern", "pancham", "pangoro", "phantump", "pumpkaboo",
        "pyroar", "quilladin", "scatterbug", "skiddo", "skrelp",
        "sliggoo", "slurpuff", "spewpa", "spritzee", "swirlix",
        "sylveon", "talonflame", "trevenant", "tyrunt", "tyrantrum",
        "vivillon", "volcanion", "xerneas", "yveltal", "zygarde"
    ]

    // MARK: - Gen 7 (88 species)
    static let gen7Species = [
        "araquanid", "bewear", "blacephalon", "bounsweet", "brionne",
        "bruxish", "buzzwole", "celesteela", "charjabug", "comfey",
        "cosmoem", "cosmog", "crabominable", "crabrawler", "cutiefly",
        "dartrix", "decidueye", "dewpider", "dhelmise", "drampa",
        "fomantis", "golisopod", "grubbin", "guzzlord", "hakamo-o",
        "incineroar", "jangmo-o", "kartana", "komala", "kommo-o",
        "litten", "lunala", "lurantis", "lusamine", "lycanroc",
        "magearna", "mareanie", "marshadow", "mimikyu", "minior",
        "morelull", "mudbray", "mudsdale", "naganadel", "necrozma",
        "nihilego", "oranguru", "oricorio", "palossand", "passimian",
        "pheromosa", "pikipek", "poipole", "popplio", "primarina",
        "pyukumuku", "ribombee", "rockruff", "rowlet", "salandit",
        "salazzle", "sandygast", "shiinotic", "silvally", "solgaleo",
        "stakataka", "steenee", "stufful", "tapu-bulu", "tapu-fini",
        "tapu-koko", "tapu-lele", "togedemaru", "torracat", "toucannon",
        "toxapex", "trumbeak", "tsareena", "turtonator", "type-null",
        "vikavolt", "wimpod", "wishiwashi", "xurkitree", "yungoos",
        "zeraora", "zorua-hisui", "zweilous-hisui"
    ]

    // MARK: - Gen 8 (89 species)
    static let gen8Species = [
        "alcremie", "appletun", "applin", "arctovish", "arctozolt",
        "barraskewda", "blipbug", "bolthund", "calyrex", "carkol",
        "centiskorch", "cinderace", "clobbopus", "coalossal", "copperajah",
        "corviknight", "corvisquire", "cramorant", "cufant", "cursola",
        "dottler", "dracloak", "dragapult", "drednaw", "dreepy",
        "drizzile", "dubwool", "duraludon", "eldegoss", "eiscue",
        "eternatus", "falinks", "flapple", "frosmoth", "galarian-darmanitan",
        "galarian-ponyta", "galarian-rapidash", "galarian-slowbro",
        "galarian-zigzagoon", "gossifleur", "grapploct", "greedent",
        "grimmsnarl", "grookey", "hatenna", "hatterene", "hattrem",
        "impidimp", "indeedee", "inteleon", "kubfu", "milcery",
        "morpeko", "morgrem", "mr-rime", "nickit", "obstagoon",
        "orbeetle", "perrserker", "pincurchin", "polteageist",
        "raboot", "regieleki", "regidrago", "rillaboom", "rolycoly",
        "rookidee", "runerigus", "sandaconda", "scorbunny", "silicobra",
        "sinistea", "sirfetchd", "sizzlipede", "skwovet", "snom",
        "sobble", "spectrier", "stonjourner", "thievul", "thwackey",
        "toxel", "toxtricity", "urshifu", "wooloo", "yamper",
        "zamazenta", "zacian", "zarude", "glastrier"
    ]
}
