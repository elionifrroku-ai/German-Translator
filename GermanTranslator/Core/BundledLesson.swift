import Foundation

public enum BundledLessonFactory {
    public static let lessonID = "bundled-baeckerladen"

    public static func make() -> Lesson {
        let turns: [(speaker: String, german: String, albanian: String, start: TimeInterval, end: TimeInterval)] = [
            ("Jonas", "Guten Morgen, Mira! Wie geht es dir heute?", "Mirëmëngjes, Mira! Si je sot?", 0.0, 4.4),
            ("Mira", "Guten Morgen, Jonas. Mir geht es gut, danke. Und dir?", "Mirëmëngjes, Jonas. Jam mirë, faleminderit. Po ti?", 4.4, 9.2),
            ("Jonas", "Auch gut. Ich habe heute großen Hunger. Die Brötchen riechen wunderbar.", "Edhe unë mirë. Sot kam uri të madhe. Bukëzat kanë erë të mrekullueshme.", 9.2, 16.0),
            ("Mira", "Ja, frisch aus dem Ofen. Was möchtest du kaufen?", "Po, të freskëta nga furra. Çfarë do të blesh?", 16.0, 21.2),
            ("Jonas", "Zwei Roggenbrötchen und ein Stück Apfelkuchen, bitte.", "Dy bukëza thekre dhe një copë tortë me mollë, të lutem.", 21.2, 26.4),
            ("Mira", "Sehr gerne. Möchtest du den Kuchen zum Mitnehmen oder hier essen?", "Me kënaqësi. Tortën e do për ta marrë me vete apo për ta ngrënë këtu?", 26.4, 32.6),
            ("Jonas", "Zum Mitnehmen. Ich muss noch zur Arbeit, aber ich mache einen kurzen Spaziergang durch den Park.", "Për ta marrë me vete. Duhet të shkoj në punë, por bëj një shëtitje të shkurtër nëpër park.", 32.6, 41.5),
            ("Mira", "Das ist eine gute Idee. Das Wetter ist heute endlich freundlich.", "Kjo është një ide e mirë. Moti sot më në fund është i këndshëm.", 41.5, 47.8),
            ("Jonas", "Gestern hat es den ganzen Tag geregnet. Ich war fast den ganzen Nachmittag zu Hause.", "Dje ka rënë shi gjithë ditën. Gati gjithë pasditen isha në shtëpi.", 47.8, 55.6),
            ("Mira", "Ich auch. Deshalb habe ich Brot gebacken und ein bisschen Deutsch mit meiner Nachbarin geübt.", "Edhe unë. Prandaj kam pjekur bukë dhe kam ushtruar pak gjermanisht me fqinjën time.", 55.6, 64.2),
            ("Jonas", "Wirklich? Deine Nachbarin lernt Deutsch?", "Vërtet? Fqinjja jote mëson gjermanisht?", 64.2, 68.4),
            ("Mira", "Ja. Sie kommt aus Albanien und möchte sich im Alltag sicherer fühlen.", "Po. Ajo vjen nga Shqipëria dhe dëshiron të ndihet më e sigurt në jetën e përditshme.", 68.4, 75.8),
            ("Jonas", "Das klingt nach einem klugen Plan. Kleine Gespräche helfen oft mehr als lange Listen mit Vokabeln.", "Kjo tingëllon si një plan i zgjuar. Bisedat e shkurtra shpesh ndihmojnë më shumë se listat e gjata me fjalë.", 75.8, 85.0),
            ("Mira", "Genau. Wir wiederholen Sätze aus dem Bäckerladen, vom Arzt und von der Bushaltestelle.", "Saktë. Ne përsërisim fjali nga furra e bukës, te mjeku dhe nga stacioni i autobusit.", 85.0, 93.0),
            ("Jonas", "Dann sind wir heute dein Unterrichtsmaterial.", "Atëherë ne sot jemi materiali yt mësimor.", 93.0, 97.2),
            ("Mira", "Vorsicht, ich stelle gleich eine Prüfungsfrage: Wie viel kostet das alles?", "Kujdes, tani bëj një pyetje provimi: sa kushtojnë të gjitha këto?", 97.2, 104.0),
            ("Jonas", "Moment, ich rechne. Zwei Brötchen und ein Stück Kuchen... Das macht sechs Euro fünfzig, oder?", "Një moment, llogaris. Dy bukëza dhe një copë ëmbëlsirë... Bën gjashtë euro e pesëdhjetë, apo jo?", 104.0, 113.5),
            ("Mira", "Fast. Es sind sechs Euro achtzig, weil der Apfelkuchen heute etwas teurer ist.", "Gati. Janë gjashtë euro e tetëdhjetë, sepse torta me mollë sot është pak më e shtrenjtë.", 113.5, 121.4),
            ("Jonas", "Gut, dann zahle ich bar. Vielen Dank und bis bald!", "Mirë, atëherë paguaj me para në dorë. Shumë faleminderit dhe shihemi së shpejti!", 121.4, 127.8),
            ("Mira", "Danke dir. Gute Fahrt zur Arbeit und viel Erfolg beim Spaziergang!", "Faleminderit. Udhëtim të mbarë për në punë dhe suksese me shëtitjen!", 127.8, 134.5)
        ]

        let cues: [CaptionCue] = turns.enumerated().map { index, turn in
            CaptionCue(
                id: "bundled-\(index + 1)",
                time: TimeRange(start: turn.start, end: turn.end),
                text: turn.german,
                speaker: turn.speaker
            )
        }

        let groups = [
            Array(0...1),
            Array(2...3),
            Array(4...5),
            Array(6...7),
            Array(8...9),
            Array(10...11),
            Array(12...13),
            Array(14...15),
            Array(16...17),
            Array(18...19)
        ]

        let questions: [(String, [String], String, String)] = [
            ("Wie begrüßt Jonas Mira?", ["guten", "morgen"], "Guten Morgen, Mira!", "Jonas e përshëndet me «Guten Morgen»."),
            ("Warum hat Jonas Hunger, und was riecht wunderbar?", ["hunger", "broetchen", "brötchen"], "Er hat großen Hunger, und die Brötchen riechen wunderbar.", "Ai ka uri dhe bukëzat kanë erë të mirë."),
            ("Was bestellt Jonas?", ["zwei", "roggenbroetchen", "apfelkuchen"], "Zwei Roggenbrötchen und ein Stück Apfelkuchen.", "Ai porosit dy bukëza thekre dhe tortë me mollë."),
            ("Warum nimmt Jonas den Kuchen mit?", ["arbeit", "mitnehmen"], "Zum Mitnehmen, weil er noch zur Arbeit muss.", "E merr me vete sepse duhet të shkojë në punë."),
            ("Was hat Mira gestern gemacht?", ["brot", "deutsch", "nachbarin"], "Sie hat Brot gebacken und Deutsch mit ihrer Nachbarin geübt.", "Ka pjekur bukë dhe ka ushtruar gjermanisht me fqinjën."),
            ("Woher kommt Miras Nachbarin, und warum lernt sie Deutsch?", ["albanien", "alltag"], "Sie kommt aus Albanien und möchte sich im Alltag sicherer fühlen.", "Ajo vjen nga Shqipëria dhe do të ndihet më e sigurt çdo ditë."),
            ("Was wiederholt Mira mit ihrer Nachbarin?", ["saetze", "sätze", "baeckerladen", "arzt"], "Sätze aus dem Bäckerladen, vom Arzt und von der Bushaltestelle.", "Fjali nga furra, mjeku dhe stacioni i autobusit."),
            ("Welche Frage stellt Mira als Prüfungsfrage?", ["wie", "viel", "kostet"], "Wie viel kostet das alles?", "Ajo pyet sa kushtojnë të gjitha."),
            ("Wie viel kostet die Bestellung wirklich?", ["sechs", "achtzig", "euro"], "Sechs Euro achtzig.", "Kushton gjashtë euro e tetëdhjetë."),
            ("Wie bezahlt Jonas am Ende?", ["bar", "danke"], "Er zahlt bar und sagt vielen Dank.", "Paguan me para në dorë dhe falënderon.")
        ]

        let tutorSets: [[TutorPrompt]] = [
            [
                TutorPrompt(germanQuestion: "Begrüße Mira höflich auf Deutsch.", expectedKeywords: ["guten", "morgen"], sampleAnswerGerman: "Guten Morgen, Mira! Wie geht es dir?", topicAlbanian: "Përshëndetje e sjellshme"),
                TutorPrompt(germanQuestion: "Frage jetzt, wie es Jonas geht.", expectedKeywords: ["wie", "geht"], sampleAnswerGerman: "Wie geht es dir heute?", topicAlbanian: "Pyetje për gjendjen"),
                TutorPrompt(germanQuestion: "Antworte kurz, dass es dir gut geht.", expectedKeywords: ["gut", "danke"], sampleAnswerGerman: "Mir geht es gut, danke.", topicAlbanian: "Përgjigje e shkurtër")
            ],
            [
                TutorPrompt(germanQuestion: "Sage, dass du Hunger hast.", expectedKeywords: ["hunger"], sampleAnswerGerman: "Ich habe großen Hunger.", topicAlbanian: "Uri"),
                TutorPrompt(germanQuestion: "Beschreibe den Geruch der Brötchen.", expectedKeywords: ["broetchen", "brötchen", "wunderbar"], sampleAnswerGerman: "Die Brötchen riechen wunderbar.", topicAlbanian: "Përshkrimi i erës"),
                TutorPrompt(germanQuestion: "Frage, was die andere Person kaufen möchte.", expectedKeywords: ["was", "kaufen"], sampleAnswerGerman: "Was möchtest du kaufen?", topicAlbanian: "Pyetje për blerjen")
            ],
            [
                TutorPrompt(germanQuestion: "Bestelle zwei Brötchen und Kuchen.", expectedKeywords: ["zwei", "kuchen"], sampleAnswerGerman: "Zwei Roggenbrötchen und ein Stück Apfelkuchen, bitte.", topicAlbanian: "Porosia"),
                TutorPrompt(germanQuestion: "Frage, ob der Kuchen zum Mitnehmen ist.", expectedKeywords: ["mitnehmen"], sampleAnswerGerman: "Möchtest du den Kuchen zum Mitnehmen?", topicAlbanian: "Për ta marrë me vete"),
                TutorPrompt(germanQuestion: "Antworte höflich mit «sehr gerne».", expectedKeywords: ["gerne"], sampleAnswerGerman: "Sehr gerne.", topicAlbanian: "Përgjigje e sjellshme")
            ],
            [
                TutorPrompt(germanQuestion: "Erkläre, warum du etwas zum Mitnehmen willst.", expectedKeywords: ["arbeit", "weil"], sampleAnswerGerman: "Zum Mitnehmen, weil ich zur Arbeit muss.", topicAlbanian: "Arsyeja"),
                TutorPrompt(germanQuestion: "Schlage einen kurzen Spaziergang vor.", expectedKeywords: ["spaziergang", "park"], sampleAnswerGerman: "Ich mache einen kurzen Spaziergang durch den Park.", topicAlbanian: "Shëtitja"),
                TutorPrompt(germanQuestion: "Sprich über das freundliche Wetter.", expectedKeywords: ["wetter", "freundlich"], sampleAnswerGerman: "Das Wetter ist heute endlich freundlich.", topicAlbanian: "Moti")
            ],
            [
                TutorPrompt(germanQuestion: "Sage, dass es gestern geregnet hat.", expectedKeywords: ["gestern", "geregnet"], sampleAnswerGerman: "Gestern hat es den ganzen Tag geregnet.", topicAlbanian: "Shiu i djeshem"),
                TutorPrompt(germanQuestion: "Erkläre, was du zu Hause gemacht hast.", expectedKeywords: ["brot", "gebacken"], sampleAnswerGerman: "Ich habe Brot gebacken.", topicAlbanian: "Në shtëpi"),
                TutorPrompt(germanQuestion: "Ergänze, mit wem du Deutsch geübt hast.", expectedKeywords: ["nachbarin", "deutsch"], sampleAnswerGerman: "Ich habe Deutsch mit meiner Nachbarin geübt.", topicAlbanian: "Ushtrim me fqinjën")
            ],
            [
                TutorPrompt(germanQuestion: "Frage, woher die Nachbarin kommt.", expectedKeywords: ["woher", "kommt"], sampleAnswerGerman: "Woher kommt deine Nachbarin?", topicAlbanian: "Origjina"),
                TutorPrompt(germanQuestion: "Sage, dass sie aus Albanien kommt.", expectedKeywords: ["albanien"], sampleAnswerGerman: "Sie kommt aus Albanien.", topicAlbanian: "Shqipëria"),
                TutorPrompt(germanQuestion: "Erkläre das Lernziel im Alltag.", expectedKeywords: ["alltag", "sicherer"], sampleAnswerGerman: "Sie möchte sich im Alltag sicherer fühlen.", topicAlbanian: "Qëllimi")
            ],
            [
                TutorPrompt(germanQuestion: "Warum helfen kleine Gespräche?", expectedKeywords: ["helfen", "gespraeche", "gespräche"], sampleAnswerGerman: "Kleine Gespräche helfen oft mehr als lange Listen.", topicAlbanian: "Bisedat e shkurtra"),
                TutorPrompt(germanQuestion: "Nenne drei Alltagssituationen zum Üben.", expectedKeywords: ["arzt", "bushaltestelle"], sampleAnswerGerman: "Bäckerladen, Arzt und Bushaltestelle.", topicAlbanian: "Situata të përditshme"),
                TutorPrompt(germanQuestion: "Stimme höflich zu.", expectedKeywords: ["genau"], sampleAnswerGerman: "Genau.", topicAlbanian: "Miratim")
            ],
            [
                TutorPrompt(germanQuestion: "Mache einen Scherz über Unterrichtsmaterial.", expectedKeywords: ["unterrichtsmaterial"], sampleAnswerGerman: "Dann sind wir heute dein Unterrichtsmaterial.", topicAlbanian: "Shaka e lehtë"),
                TutorPrompt(germanQuestion: "Stelle die Preisfrage.", expectedKeywords: ["wie", "viel", "kostet"], sampleAnswerGerman: "Wie viel kostet das alles?", topicAlbanian: "Pyetja e çmimit"),
                TutorPrompt(germanQuestion: "Bitte um einen Moment zum Rechnen.", expectedKeywords: ["moment", "rechne"], sampleAnswerGerman: "Moment, ich rechne.", topicAlbanian: "Koha për të llogaritur")
            ],
            [
                TutorPrompt(germanQuestion: "Schätze den Preis auf Deutsch.", expectedKeywords: ["euro"], sampleAnswerGerman: "Das macht sechs Euro fünfzig.", topicAlbanian: "Vlerësimi i çmimit"),
                TutorPrompt(germanQuestion: "Korrigiere den Preis höflich.", expectedKeywords: ["achtzig", "weil"], sampleAnswerGerman: "Es sind sechs Euro achtzig, weil der Kuchen teurer ist.", topicAlbanian: "Korrigjimi"),
                TutorPrompt(germanQuestion: "Erkläre, warum der Kuchen teurer ist.", expectedKeywords: ["apfelkuchen", "teurer"], sampleAnswerGerman: "Der Apfelkuchen ist heute etwas teurer.", topicAlbanian: "Arsyeja e çmimit")
            ],
            [
                TutorPrompt(germanQuestion: "Sage, dass du bar zahlst.", expectedKeywords: ["bar", "zahle"], sampleAnswerGerman: "Dann zahle ich bar.", topicAlbanian: "Pagesa"),
                TutorPrompt(germanQuestion: "Verabschiede dich freundlich.", expectedKeywords: ["bis", "bald", "danke"], sampleAnswerGerman: "Vielen Dank und bis bald!", topicAlbanian: "Lamtumira"),
                TutorPrompt(germanQuestion: "Wünsche eine gute Fahrt zur Arbeit.", expectedKeywords: ["fahrt", "arbeit"], sampleAnswerGerman: "Gute Fahrt zur Arbeit und viel Erfolg!", topicAlbanian: "Urime")
            ]
        ]

        let excerpts: [Excerpt] = groups.enumerated().map { index, ids in
            let slice = ids.map { turns[$0] }
            let dialogue = slice.map { turn in
                DialogueTurn(
                    speaker: turn.speaker,
                    german: turn.german,
                    albanian: turn.albanian,
                    time: TimeRange(start: turn.start, end: turn.end)
                )
            }
            let q = questions[index]
            let germanJoined = slice.map(\.german).joined(separator: " ")
            let time = TimeRange(start: slice.first!.start, end: slice.last!.end)
            let level = CEFREstimator().estimate(text: germanJoined, time: time).level
            return Excerpt(
                id: "bundled-excerpt-\(index + 1)",
                title: "Fragment \(index + 1)",
                turns: dialogue,
                time: time,
                estimatedLevel: level,
                question: ComprehensionQuestion(
                    promptGerman: q.0,
                    expectedKeywords: q.1,
                    sampleAnswerGerman: q.2,
                    hintAlbanian: q.3
                ),
                tutorPrompts: tutorSets[index]
            )
        }

        let transcript = Transcript(
            cues: cues,
            plainText: turns.map { "\($0.speaker): \($0.german)" }.joined(separator: "\n"),
            source: .bundled
        )

        return Lesson(
            id: lessonID,
            title: "Beim Bäcker am Morgen",
            titleAlbanian: "Në furrën e bukës në mëngjes",
            topic: "Bäckerei",
            source: .bundled,
            transcript: transcript,
            excerpts: excerpts,
            isBundled: true
        )
    }

    public static func sampleWebVTT() -> String {
        """
        WEBVTT

        00:00:00.000 --> 00:00:04.400
        Jonas: Guten Morgen, Mira! Wie geht es dir heute?

        00:00:04.400 --> 00:00:09.200
        Mira: Guten Morgen, Jonas. Mir geht es gut, danke. Und dir?
        """
    }

    public static func sampleSRT() -> String {
        """
        1
        00:00:09,200 --> 00:00:16,000
        Jonas: Auch gut. Ich habe heute großen Hunger.

        2
        00:00:16,000 --> 00:00:21,200
        Mira: Ja, frisch aus dem Ofen. Was möchtest du kaufen?
        """
    }
}
