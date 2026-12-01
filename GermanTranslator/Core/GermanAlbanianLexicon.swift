import Foundation

public struct GermanAlbanianLexicon: Sendable {
    public let pairs: [String: String]

    public init(extra: [String: String] = [:]) {
        var table = Self.base
        extra.forEach { table[$0.key.lowercased()] = $0.value }
        self.pairs = table
    }

    public func lookup(_ german: String) -> String? {
        pairs[normalize(german)]
    }

    public func translatePhrase(_ german: String) -> String {
        let trimmed = german.trimmingCharacters(in: .whitespacesAndNewlines)
        if let exact = lookup(trimmed) { return exact }
        if let lower = lookup(trimmed.lowercased()) { return lower }

        let sentences = CaptionParser().splitSentences(trimmed)
        if sentences.count > 1 {
            return sentences.map(translatePhrase).joined(separator: " ")
        }

        if let speakerSplit = splitLeadingSpeaker(trimmed) {
            return "\(speakerSplit.speaker): \(translatePhrase(speakerSplit.body))"
        }

        let tokens = tokenizeKeepingPunctuation(trimmed)
        var translated: [String] = []
        var index = 0
        while index < tokens.count {
            if tokens[index].isWhitespaceOrPunctuation {
                translated.append(tokens[index].raw)
                index += 1
                continue
            }
            if index + 2 < tokens.count,
               let three = lookup(tokens[index].normalized + " " + tokens[index + 1].normalized + " " + tokens[index + 2].normalized) {
                translated.append(three)
                index += 3
                continue
            }
            if index + 1 < tokens.count,
               let two = lookup(tokens[index].normalized + " " + tokens[index + 1].normalized) {
                translated.append(two)
                index += 2
                continue
            }
            if let one = lookup(tokens[index].normalized) {
                translated.append(one)
            } else {
                translated.append(tokens[index].raw)
            }
            index += 1
        }
        return cleanup(translated.joined(separator: " "))
    }

    private func splitLeadingSpeaker(_ text: String) -> (speaker: String, body: String)? {
        guard let range = text.range(of: ": ") else { return nil }
        let speaker = String(text[..<range.lowerBound])
        let body = String(text[range.upperBound...])
        guard speaker.count <= 24, speaker.split(separator: " ").count <= 3 else { return nil }
        return (speaker, body)
    }

    private struct Token {
        var raw: String
        var normalized: String
        var isWhitespaceOrPunctuation: Bool
    }

    private func tokenizeKeepingPunctuation(_ text: String) -> [Token] {
        var tokens: [Token] = []
        var current = ""
        func flush() {
            let value = current
            current = ""
            guard !value.isEmpty else { return }
            let isWord = value.unicodeScalars.contains(where: { CharacterSet.letters.contains($0) })
            tokens.append(Token(raw: value, normalized: normalize(value), isWhitespaceOrPunctuation: !isWord))
        }
        for character in text {
            if character.isWhitespace {
                flush()
                continue
            }
            if ".,!?;:".contains(character) {
                flush()
                tokens.append(Token(raw: String(character), normalized: String(character), isWhitespaceOrPunctuation: true))
            } else {
                current.append(character)
            }
        }
        flush()
        return tokens
    }

    private func cleanup(_ text: String) -> String {
        text.replacingOccurrences(of: " +", with: " ", options: .regularExpression)
            .replacingOccurrences(of: " ,", with: ",")
            .replacingOccurrences(of: " .", with: ".")
            .replacingOccurrences(of: " !", with: "!")
            .replacingOccurrences(of: " ?", with: "?")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func normalize(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "ä", with: "ae")
            .replacingOccurrences(of: "ö", with: "oe")
            .replacingOccurrences(of: "ü", with: "ue")
            .replacingOccurrences(of: "ß", with: "ss")
            .trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespacesAndNewlines))
    }

    private static let base: [String: String] = {
        var table: [String: String] = [:]
        let rows: [(String, String)] = [
            ("guten morgen", "mirëmëngjes"),
            ("guten tag", "mirëdita"),
            ("guten abend", "mirëmbrëma"),
            ("hallo", "përshëndetje"),
            ("tschüss", "mirupafshim"),
            ("bis bald", "shihemi së shpejti"),
            ("wie geht es dir", "si je"),
            ("wie geht es dir heute", "si je sot"),
            ("mir geht es gut", "jam mirë"),
            ("danke", "faleminderit"),
            ("bitte", "të lutem"),
            ("und dir", "po ti"),
            ("auch gut", "edhe unë mirë"),
            ("ich", "unë"),
            ("du", "ti"),
            ("er", "ai"),
            ("sie", "ajo"),
            ("wir", "ne"),
            ("ihr", "ju"),
            ("heute", "sot"),
            ("gestern", "dje"),
            ("morgen", "nesër"),
            ("jetzt", "tani"),
            ("hier", "këtu"),
            ("da", "atje"),
            ("gut", "mirë"),
            ("schlecht", "keq"),
            ("gross", "i madh"),
            ("groß", "i madh"),
            ("klein", "i vogël"),
            ("ja", "po"),
            ("nein", "jo"),
            ("und", "dhe"),
            ("oder", "ose"),
            ("aber", "por"),
            ("nicht", "jo"),
            ("auch", "edhe"),
            ("sehr", "shumë"),
            ("viel", "shumë"),
            ("wenig", "pak"),
            ("was", "çfarë"),
            ("wer", "kush"),
            ("wo", "ku"),
            ("wie", "si"),
            ("wann", "kur"),
            ("warum", "pse"),
            ("haben", "kam"),
            ("habe", "kam"),
            ("hat", "ka"),
            ("bin", "jam"),
            ("bist", "je"),
            ("ist", "është"),
            ("sind", "janë"),
            ("gehen", "shkoj"),
            ("kommen", "vij"),
            ("kommt", "vjen"),
            ("machen", "bëj"),
            ("mache", "bëj"),
            ("sehen", "shoh"),
            ("sprechen", "flas"),
            ("essen", "ha"),
            ("trinken", "pi"),
            ("kaufen", "blej"),
            ("wohnen", "banoj"),
            ("arbeiten", "punoj"),
            ("lernen", "mësoj"),
            ("lernt", "mëson"),
            ("deutsch", "gjermanisht"),
            ("brot", "bukë"),
            ("brötchen", "bukëza"),
            ("roggenbrötchen", "bukëza thekre"),
            ("kuchen", "ëmbëlsirë"),
            ("apfelkuchen", "tortë me mollë"),
            ("wasser", "ujë"),
            ("kaffee", "kafe"),
            ("tee", "çaj"),
            ("haus", "shtëpi"),
            ("wohnung", "banesë"),
            ("stadt", "qytet"),
            ("park", "park"),
            ("arbeit", "punë"),
            ("zur arbeit", "në punë"),
            ("wetter", "moti"),
            ("nachbarin", "fqinjja"),
            ("nachbar", "fqinji"),
            ("alltag", "jeta e përditshme"),
            ("im alltag", "në jetën e përditshme"),
            ("plan", "plan"),
            ("spaziergang", "shëtitje"),
            ("stück", "copë"),
            ("stueck", "copë"),
            ("hunger", "uri"),
            ("großen hunger", "uri të madhe"),
            ("bar", "me para në dorë"),
            ("kosten", "kushtojnë"),
            ("kostet", "kushton"),
            ("frage", "pyetje"),
            ("nachmittag", "pasdite"),
            ("freundlich", "i sjellshëm"),
            ("kurz", "i shkurtër"),
            ("lange", "gjatë"),
            ("besser", "më mirë"),
            ("mehr", "më shumë"),
            ("helfen", "ndihmojnë"),
            ("wiederholen", "përsërisim"),
            ("üben", "ushtrojmë"),
            ("ueben", "ushtrojmë"),
            ("fühlen", "ndjehem"),
            ("fuehlen", "ndjehem"),
            ("sicher", "i sigurt"),
            ("albanien", "Shqipëria"),
            ("aus albanien", "nga Shqipëria"),
            ("zwei", "dy"),
            ("drei", "tre"),
            ("vier", "katër"),
            ("fünf", "pesë"),
            ("fuenf", "pesë"),
            ("sechs", "gjashtë"),
            ("sieben", "shtatë"),
            ("acht", "tetë"),
            ("neun", "nëntë"),
            ("zehn", "dhjetë"),
            ("euro", "euro"),
            ("frisch", "i freskët"),
            ("ofen", "furra"),
            ("bäckerladen", "furra e bukës"),
            ("baeckerladen", "furra e bukës"),
            ("arzt", "mjeku"),
            ("bushaltestelle", "stacioni i autobusit"),
            ("vokabeln", "fjalët"),
            ("gespräche", "biseda"),
            ("gespraeche", "biseda"),
            ("idee", "ide"),
            ("gute idee", "ide e mirë"),
            ("zum mitnehmen", "për ta marrë me vete"),
            ("hier essen", "për ta ngrënë këtu"),
            ("viel erfolg", "suksese"),
            ("gute fahrt", "udhëtim të mbarë"),
            ("vielen dank", "shumë faleminderit"),
            ("sehr gerne", "me kënaqësi"),
            ("wirklich", "vërtet"),
            ("genau", "saktë"),
            ("deshalb", "prandaj"),
            ("endlich", "më në fund"),
            ("fast", "gati"),
            ("moment", "një moment"),
            ("rechne", "llogaris"),
            ("zahle", "paguaj"),
            ("bar", "me para në dorë"),
            ("regnet", "bie shi"),
            ("geregnet", "ka rënë shi"),
            ("zu hause", "në shtëpi"),
            ("gebacken", "kam pjekur"),
            ("geübt", "kam ushtruar"),
            ("geuebt", "kam ushtruar"),
            ("unterrichtsmaterial", "material mësimor"),
            ("vorsicht", "kujdes"),
            ("prüfungsfrage", "pyetje provimi"),
            ("pruefungsfrage", "pyetje provimi"),
            ("wie viel", "sa"),
            ("das alles", "të gjitha këto"),
            ("macht", "bën"),
            ("oder", "apo"),
            ("weil", "sepse"),
            ("etwas", "pak"),
            ("teurer", "më shtrenjtë"),
            ("dann", "atëherë"),
            ("noch", "ende"),
            ("muss", "duhet"),
            ("möchtest du", "do"),
            ("moechtest du", "do"),
            ("was möchtest du kaufen", "çfarë do të blesh"),
            ("ich muss noch zur arbeit", "duhet të shkoj në punë"),
            ("das wetter ist heute endlich freundlich", "moti sot më në fund është i këndshëm"),
            ("klingen", "tingëllon"),
            ("klingt nach", "tingëllon si"),
            ("klugen plan", "plan i zgjuar"),
            ("kleine gespräche", "biseda të shkurtra"),
            ("helfen oft mehr", "shpesh ndihmojnë më shumë"),
            ("lange listen", "lista të gjata"),
            ("sätze", "fjali"),
            ("saetze", "fjali"),
            ("aus dem bäckerladen", "nga furra e bukës"),
            ("vom arzt", "te mjeku"),
            ("von der bushaltestelle", "nga stacioni i autobusit"),
            ("ich habe heute großen hunger", "sot kam uri të madhe"),
            ("die brötchen riechen wunderbar", "bukëzat kanë erë të mrekullueshme"),
            ("frisch aus dem ofen", "të freskëta nga furra"),
            ("zwei roggenbrötchen und ein stück apfelkuchen bitte", "dy bukëza thekre dhe një copë tortë me mollë, të lutem"),
            ("möchtest du den kuchen zum mitnehmen oder hier essen", "tortën e do për ta marrë me vete apo për ta ngrënë këtu"),
            ("zum mitnehmen", "për ta marrë me vete"),
            ("ich mache einen kurzen spaziergang durch den park", "bëj një shëtitje të shkurtër nëpër park"),
            ("das ist eine gute idee", "kjo është një ide e mirë"),
            ("gestern hat es den ganzen tag geregnet", "dje ka rënë shi gjithë ditën"),
            ("ich war fast den ganzen nachmittag zu hause", "gati gjithë pasditen isha në shtëpi"),
            ("ich auch", "edhe unë"),
            ("deshalb habe ich brot gebacken", "prandaj kam pjekur bukë"),
            ("ein bisschen deutsch", "pak gjermanisht"),
            ("mit meiner nachbarin", "me fqinjën time"),
            ("deine nachbarin lernt deutsch", "fqinjja jote mëson gjermanisht"),
            ("sie kommt aus albanien", "ajo vjen nga Shqipëria"),
            ("sie möchte sich im alltag sicherer fühlen", "ajo dëshiron të ndihet më e sigurt në jetën e përditshme"),
            ("das klingt nach einem klugen plan", "kjo tingëllon si një plan i zgjuar"),
            ("dann sind wir heute dein unterrichtsmaterial", "atëherë ne sot jemi materiali yt mësimor"),
            ("wie viel kostet das alles", "sa kushtojnë të gjitha këto"),
            ("das macht sechs euro fünfzig", "bën gjashtë euro e pesëdhjetë"),
            ("es sind sechs euro achtzig", "janë gjashtë euro e tetëdhjetë"),
            ("weil der apfelkuchen heute etwas teurer ist", "sepse torta me mollë sot është pak më e shtrenjtë"),
            ("dann zahle ich bar", "atëherë paguaj me para në dorë"),
            ("gute fahrt zur arbeit", "udhëtim të mbarë për në punë"),
            ("viel erfolg beim spaziergang", "suksese me shëtitjen"),
            ("wie begrüsst jonas mira", "si e përshëndet Jonas Mira-n"),
            ("wie begrußt jonas mira", "si e përshëndet Jonas Mira-n")
        ]
        for (german, albanian) in rows {
            table[german] = albanian
            let folded = german
                .replacingOccurrences(of: "ä", with: "ae")
                .replacingOccurrences(of: "ö", with: "oe")
                .replacingOccurrences(of: "ü", with: "ue")
                .replacingOccurrences(of: "ß", with: "ss")
            table[folded] = albanian
        }
        return table
    }()
}

public struct OnDevicePhraseTranslator: Sendable {
    private let lexicon: GermanAlbanianLexicon

    public init(lexicon: GermanAlbanianLexicon = GermanAlbanianLexicon()) {
        self.lexicon = lexicon
    }

    public func translateGermanToAlbanian(_ text: String) -> (text: String, engine: String) {
        (lexicon.translatePhrase(text), "lexicon-on-device")
    }
}
