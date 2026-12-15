import Foundation
import SwiftUI

struct StorePackDefinition: Identifiable, Equatable {
    let packId: String
    let productID: String
    let name: String
    let subtitle: String
    let fallbackPrice: String
    let iconName: String
    let ageBands: [AgeBand]
    let isSeasonal: Bool
    let activities: [ClassroomActivity]

    var id: String { packId }

    var primaryAgeBand: AgeBand {
        ageBands.first ?? .earlyElementary
    }

    var accentColor: Color {
        isSeasonal ? .blue : primaryAgeBand.color
    }

    func matches(ageBands selected: Set<AgeBand>) -> Bool {
        guard !selected.isEmpty else { return true }
        return ageBands.contains(where: { selected.contains($0) })
    }
}

struct GradeBundleDefinition: Identifiable, Equatable {
    let productID: String
    let ageBand: AgeBand
    let name: String
    let subtitle: String
    let fallbackPrice: String
    let includedPackProductIDs: [String]

    var id: String { productID }
}

/// Pure entitlement & catalog helper decoupled from StoreKit for deterministic unit testing.
enum PackEntitlementResolver {
    static func unlockedPacks(
        purchasedProductIDs: Set<String>,
        debugUnlockAll: Bool = false
    ) -> [StorePackDefinition] {
        if debugUnlockAll {
            return StorePackCatalog.allPacks
        }
        return StorePackCatalog.allPacks.filter { pack in
            isPackUnlocked(pack: pack, purchasedProductIDs: purchasedProductIDs)
        }
    }

    static func isPackUnlocked(
        pack: StorePackDefinition,
        purchasedProductIDs: Set<String>,
        debugUnlockAll: Bool = false
    ) -> Bool {
        if debugUnlockAll { return true }
        if purchasedProductIDs.contains(pack.productID) {
            return true
        }
        // Check if any purchased grade-band bundle includes this pack
        for bundle in StorePackCatalog.bundles where purchasedProductIDs.contains(bundle.productID) {
            if bundle.includedPackProductIDs.contains(pack.productID) {
                return true
            }
        }
        return false
    }

    static func isBundleUnlocked(
        bundle: GradeBundleDefinition,
        purchasedProductIDs: Set<String>,
        debugUnlockAll: Bool = false
    ) -> Bool {
        if debugUnlockAll || purchasedProductIDs.contains(bundle.productID) {
            return true
        }
        // Also treated as owned if all included packs were bought individually
        return bundle.includedPackProductIDs.allSatisfy { purchasedProductIDs.contains($0) }
    }
}

enum StorePackCatalog {
    // MARK: - Product IDs
    static let bundlePreK = "com.classspark.bundle.prek"
    static let bundleGrades12 = "com.classspark.bundle.grades12"
    static let bundleGrades35 = "com.classspark.bundle.grades35"

    static let packPreKIndoor = "com.classspark.pack.prek.indoor"
    static let packPreKCalm = "com.classspark.pack.prek.calm"
    static let packPreKLetters = "com.classspark.pack.prek.letters"
    static let packPreKNumbers = "com.classspark.pack.prek.numbers"

    static let packG12Indoor = "com.classspark.pack.g12.indoor"
    static let packG12Calm = "com.classspark.pack.g12.calm"
    static let packG12Phonics = "com.classspark.pack.g12.phonics"
    static let packG12Math = "com.classspark.pack.g12.math"

    static let packG35Indoor = "com.classspark.pack.g35.indoor"
    static let packG35Mindful = "com.classspark.pack.g35.mindful"
    static let packG35STEM = "com.classspark.pack.g35.stem"
    static let packG35Writing = "com.classspark.pack.g35.writing"

    static let packSeasonalWinter = "com.classspark.pack.seasonal.winter"

    static var allProductIDs: [String] {
        bundles.map(\.productID) + allPacks.map(\.productID)
    }

    // MARK: - Grade-Band Bundles ($4.99 each — saves vs. $5.96 individual)
    static let bundles: [GradeBundleDefinition] = [
        GradeBundleDefinition(
            productID: bundlePreK,
            ageBand: .earlyChildhood,
            name: "Complete Pre-K & K Bundle",
            subtitle: "All 4 Pre-K & Kindergarten packs (36 sparks) — save vs. buying separately!",
            fallbackPrice: "$4.99",
            includedPackProductIDs: [packPreKIndoor, packPreKCalm, packPreKLetters, packPreKNumbers]
        ),
        GradeBundleDefinition(
            productID: bundleGrades12,
            ageBand: .earlyElementary,
            name: "Complete Grades 1–2 Bundle",
            subtitle: "All 4 Grades 1–2 packs (36 sparks) — Indoor Recess, Calm-Down, Phonics & Math!",
            fallbackPrice: "$4.99",
            includedPackProductIDs: [packG12Indoor, packG12Calm, packG12Phonics, packG12Math]
        ),
        GradeBundleDefinition(
            productID: bundleGrades35,
            ageBand: .upperElementary,
            name: "Complete Grades 3–5 Bundle",
            subtitle: "All 4 Grades 3–5 packs (36 sparks) — Strategy, Focus Reset, STEM & Writing!",
            fallbackPrice: "$4.99",
            includedPackProductIDs: [packG35Indoor, packG35Mindful, packG35STEM, packG35Writing]
        )
    ]

    // MARK: - Helper to build stamped store activities
    private static func makePack(
        packId: String,
        productID: String,
        name: String,
        subtitle: String,
        fallbackPrice: String,
        iconName: String,
        ageBands: [AgeBand],
        isSeasonal: Bool = false,
        items: [(title: String, category: ActivityCategory, minutes: Int, instructions: String)]
    ) -> StorePackDefinition {
        let activities = items.enumerated().map { idx, item in
            ClassroomActivity(
                id: "store-\(packId)-\(idx)",
                title: item.title,
                category: item.category,
                durationMinutes: item.minutes,
                instructions: item.instructions,
                isCustom: true,
                packId: packId,
                packName: name,
                ageBands: ageBands,
                storeProductID: productID
            )
        }
        return StorePackDefinition(
            packId: packId,
            productID: productID,
            name: name,
            subtitle: subtitle,
            fallbackPrice: fallbackPrice,
            iconName: iconName,
            ageBands: ageBands,
            isSeasonal: isSeasonal,
            activities: activities
        )
    }

    // MARK: - All 13 Store Packs
    static let allPacks: [StorePackDefinition] = [
        // --- GRADES 1–2 ---
        makePack(
            packId: "store-g12-indoor",
            productID: packG12Indoor,
            name: "Rainy Day Indoor Recess",
            subtitle: "8 classroom-safe indoor recess favorites for Grades 1–2",
            fallbackPrice: "$0.99",
            iconName: "cloud.rain.fill",
            ageBands: [.earlyElementary],
            items: [
                ("Silent Ball", .teamwork, 5, "Gently toss a soft ball or plush toy around the room without making a sound—see if the whole class can reach 10 catches in a row!"),
                ("Four Corners Freeze", .movement, 5, "Label four corners 1 to 4. While teacher counts to 10 with eyes closed, tiptoe to a corner—call a number and that corner does 5 star jumps!"),
                ("Floor Is Lava Balance", .movement, 3, "Pretend the rug is glowing lava! Balance on one foot, switch feet, then stick your best superhero landing pose without wobbling."),
                ("Human Rainstorm", .teamwork, 3, "Pass a sound wave around the circle: rub palms like wind, tap fingers like drizzle, pat knees like heavy rain, then fade back to sunshine!"),
                ("Hallway Bowling Count", .movement, 4, "Pretend to bowl a giant invisible bowling ball—every time you call 'STRIKE!', leap up and give a neighbor an air high-five!"),
                ("Build a Paper Airplane", .creative, 5, "Fold a quick paper airplane at your desk, decorate the wings with a cool name, and take turns doing a gentle 1-step test glide!"),
                ("Detective Wink", .teamwork, 4, "In a circle, one secret leader changes a quiet movement while one detective in the middle gets 3 guesses to spot who's leading!"),
                ("Comic Strip in 3 Boxes", .creative, 5, "Fold paper into 3 boxes and draw a tiny 3-panel comic about a dog who accidentally wandered into our classroom!")
            ]
        ),
        makePack(
            packId: "store-g12-calm",
            productID: packG12Calm,
            name: "Calm-Down & Reset",
            subtitle: "8 gentle afternoon mindfulness & transition sparks for Grades 1–2",
            fallbackPrice: "$0.99",
            iconName: "leaf.fill",
            ageBands: [.earlyElementary],
            items: [
                ("Five-Finger Breathing", .movement, 2, "Hold up one hand like a star. Slowly trace up each finger while breathing in, and trace down the other side while breathing out."),
                ("Turtle Shell Stretch", .movement, 2, "Pull your shoulders all the way up to your ears like a turtle hiding in its shell for 3 seconds—then melt them all the way down!"),
                ("Secret Gratitude Whisper", .teamwork, 2, "In your quietest library whisper, tell a neighbor one small thing that made you smile today."),
                ("Listening Detective", .creative, 2, "Close your eyes or look at your desk for 30 silent seconds and count 3 quiet sounds you hear—then share what you noticed!"),
                ("Hot Cocoa Breath", .movement, 2, "Cup your hands like a warm mug of hot cocoa. Breathe in deeply to smell the chocolate, then blow gently across the top to cool it down!"),
                ("Quiet Cloud Doodle", .creative, 4, "Draw one big fluffy cloud and sketch one peaceful place—like a cozy reading fort, a beach, or a treehouse—inside it."),
                ("Slow-Motion High-Five", .teamwork, 2, "Stand with a partner and give the slowest, quietest high-five in history—take 5 full seconds for your hands to meet silently!"),
                ("Color Calm Scan", .creative, 2, "Without leaving your seat, quietly spot 3 blue things, 2 green things, and 1 yellow thing in the room to help your brain settle in.")
            ]
        ),
        makePack(
            packId: "store-g12-phonics",
            productID: packG12Phonics,
            name: "Sight Words & Phonics Fun",
            subtitle: "10 playful reading, rhyming & phonics game sparks for Grades 1–2",
            fallbackPrice: "$1.99",
            iconName: "textformat.abc",
            ageBands: [.earlyElementary],
            items: [
                ("Air-Write Sight Words", .movement, 3, "Use your finger like a magic wand to write 3 class sight words BIG in the air—then tiny on your palm—spelling each letter aloud!"),
                ("Syllable Stomp", .movement, 3, "Teacher calls fun words (butterfly, dinosaur, pizza, elephant) and the whole class stomps or claps once for every syllable!"),
                ("Partner Word Builders", .teamwork, 4, "With a partner, pick a word family like '-at', '-op', or '-ing' and invent as many real (and silly!) rhyming words as you can."),
                ("Sound-Hunt Spy", .creative, 3, "Pick a starting sound like 'ch', 'sh', or 'b'—scan the room and silently point to something that starts with that sound!"),
                ("Popcorn Spelling", .movement, 3, "Crouch down like popcorn kernels! Spell a sight word together—pop up with a little jump on each letter, then shout the word!"),
                ("Silly Alliteration Names", .creative, 3, "Give yourself a goofy superhero name using your first letter—like 'Bouncing Ben' or 'Super Sunny Maya'—and share at your table!"),
                ("Echo Reader Voices", .teamwork, 3, "Read a classroom sentence together as an echo—first in a giant bear voice, then a tiny mouse voice, then a proud news-reporter voice!"),
                ("Vowel Jump", .movement, 3, "Teacher says short words (cat, dog, sun, pen, pig). Touch head for A, shoulders for E, hips for I, knees for O, and toes for U!"),
                ("Partner Sentence Chain", .teamwork, 4, "Partner A picks a naming word (puppy, rocket, frog) and Partner B adds an action word (zoomed, giggled, danced) to make a silly sentence!"),
                ("Draw a Silly Compound Word", .creative, 4, "Pick a compound word like butterfly, cupcake, or rainbow and draw a funny literal picture of both parts put together!")
            ]
        ),
        makePack(
            packId: "store-g12-math",
            productID: packG12Math,
            name: "Math Facts & Number Talks",
            subtitle: "10 active mental-math & counting teamwork sparks for Grades 1–2",
            fallbackPrice: "$1.99",
            iconName: "number.circle.fill",
            ageBands: [.earlyElementary],
            items: [
                ("Make-Ten Partners", .teamwork, 3, "Teacher holds up fingers (like 6). Turn to your partner and hold up how many MORE fingers you need to make 10—high-ten when you match!"),
                ("Skip-Count March", .movement, 2, "March in place while skip-counting by 2s to 20, by 5s to 50, or by 10s to 100—freeze and pose on the final number!"),
                ("Mystery Number 20 Questions", .teamwork, 4, "Teacher thinks of a number from 1 to 20. Class teams up to ask yes/no clues ('Is it greater than 10?', 'Is it even?') to solve it!"),
                ("Even Hop, Odd Clap", .movement, 3, "Teacher calls out numbers from 1 to 30—do one hop if the number is EVEN, or one crisp clap if it's ODD!"),
                ("Shape Architect", .creative, 4, "Sketch a cool robot or castle using ONLY circles, triangles, squares, and rectangles—count how many of each shape you used!"),
                ("Doubles Cheer", .movement, 3, "Bounce with the class on doubles facts: '2 + 2 is 4, touch the floor! 3 + 3 is 6, do a kick! 4 + 4 is 8, stand up straight!'"),
                ("Human Number Line", .teamwork, 4, "Give 6 volunteers number cards (or call numbers) and have the class silently guide them into least-to-greatest order!"),
                ("Quick Coin or Object Estimate", .creative, 3, "Hold up a small jar of markers or blocks for 5 seconds—tables whisper their best estimate, then count together to see who got closest!"),
                ("Story Problem Theater", .teamwork, 4, "Act out a mini addition or subtraction story at the front of the room (e.g., 5 frogs on a log, 2 hop away) while the class solves it!"),
                ("Pattern Clap Echo", .movement, 2, "Create an AB, AAB, or ABC body pattern (clap-stomp-snap) and challenge the whole class to echo and extend it twice!")
            ]
        ),

        // --- PRE-K & KINDERGARTEN ---
        makePack(
            packId: "store-prek-indoor",
            productID: packPreKIndoor,
            name: "Wiggle & Giggle Indoor Play",
            subtitle: "8 joyful indoor recess movement & giggle games for Pre-K & K",
            fallbackPrice: "$0.99",
            iconName: "sun.max.fill",
            ageBands: [.earlyChildhood],
            items: [
                ("Sleeping Lions", .teamwork, 3, "Lie or sit super still like sleepy lions! Teacher tiptoes around—if a lion giggles or wiggles, they join the quiet lion-spotter team!"),
                ("Freeze Dance Bubbles", .movement, 3, "Pretend to pop giant floating bubbles high and low—when teacher says FREEZE, balance like a floating bubble!"),
                ("Follow the Jungle Leader", .teamwork, 3, "Pick a student leader to walk like a jungle animal (monkey, snake, giraffe) while the class copies right behind them!"),
                ("Pillow / Plush Pass", .teamwork, 3, "Pass a classroom stuffed animal gently around the circle—when teacher rings a chime, whoever holds it gives it a friendly hug!"),
                ("Indoor Puddle Jumps", .movement, 2, "Pretend there are tiny puddles on the floor! Put on imaginary rain boots and jump over 5 small puddles and 3 giant puddles!"),
                ("Musical Statues (No Music Needed)", .movement, 3, "Teacher taps a steady rhythm on a desk while kids march—the second the tapping stops, freeze like a funny zoo animal!"),
                ("Build a Pretend Fort", .creative, 3, "With a neighbor, mime building a giant cozy pillow fort, climbing inside, and sharing imaginary popcorn together!"),
                ("Silly Face Mirror", .teamwork, 2, "Face a partner and take turns making a super surprised face, a sleepy bear face, and a giggly monkey face!")
            ]
        ),
        makePack(
            packId: "store-prek-calm",
            productID: packPreKCalm,
            name: "Cozy Calm & Little Breaths",
            subtitle: "8 gentle reset & soothing transition sparks for Pre-K & K",
            fallbackPrice: "$0.99",
            iconName: "moon.stars.fill",
            ageBands: [.earlyChildhood],
            items: [
                ("Bubble Blow Breaths", .movement, 2, "Hold up an imaginary bubble wand. Take a slow breath in, then blow out super gently so you make the biggest bubble without popping it!"),
                ("Sleepy Bear Hug", .movement, 2, "Wrap both arms around yourself for a cozy bear hug, squeeze tight for 3 seconds, then open your arms wide and sigh out."),
                ("Butterfly Finger Taps", .movement, 2, "Cross hands on your chest like little butterfly wings and gently tap left, right, left, right while taking 3 calm breaths."),
                ("Quiet Starfish Hands", .movement, 2, "Spread fingers wide like a starfish, then curl them slowly into a tiny seashell—repeat 4 times super slowly."),
                ("Whisper Hello Circle", .teamwork, 2, "Pass a gentle whisper around the circle: 'Have a happy day!' See how softly it can travel all the way around."),
                ("Listen for the Bell", .creative, 2, "Close your eyes like sleepy owls. Teacher rings a chime or claps softly once—raise your hand only when you can't hear it anymore!"),
                ("Cloud Float Stretch", .movement, 2, "Reach arms up like a soft white cloud floating across the sky, sway gently side to side, then float quietly back to your seat."),
                ("Kind Heart Share", .teamwork, 2, "Put a hand on your heart and tell one friend near you something that makes you feel happy or safe.")
            ]
        ),
        makePack(
            packId: "store-prek-letters",
            productID: packPreKLetters,
            name: "ABC, Rhymes & Sound Play",
            subtitle: "10 zero-prep letter, rhyme & phonics play sparks for Pre-K & K",
            fallbackPrice: "$1.99",
            iconName: "abc",
            ageBands: [.earlyChildhood],
            items: [
                ("Letter Sound Statues", .movement, 3, "Teacher calls a letter sound like /s/ for snake or /b/ for bear—jump up and act out an animal that starts with that sound!"),
                ("Rhyme Pop-Up", .movement, 3, "Say two words aloud (cat/hat = jump up! cat/dog = stay seated!). Play 6 quick rounds to get ears tuned to rhymes!"),
                ("Clap Your Name", .teamwork, 3, "Go around 5–6 friends and clap the beats (syllables) in each classmate's name together with a big cheer!"),
                ("Air-Trace Magic Letters", .creative, 2, "Draw today's focus letter HUGE in the air, then on your knee, then with your elbow while saying its sound!"),
                ("Silly Soup Rhymes", .creative, 3, "Pretend to stir a giant pot of 'Silly Soup'—we can only add things that rhyme with 'cat' (hat, bat, mat, rat)!"),
                ("First-Sound I-Spy", .creative, 3, "Teacher says, 'I spy with my little eye something starting with /d/!' Kids point when they spot a door or desk!"),
                ("Body Letter Buddies", .teamwork, 3, "Team up with a partner to shape a giant letter T, L, V, or O using your arms together!"),
                ("Voice Volume ABCs", .movement, 2, "Sing or chant A through M in a tiny mouse whisper, then N through Z in a proud giant voice (no yelling)!"),
                ("Mystery Bag Sound Guess", .creative, 3, "Describe a pretend item in a mystery bag by its starting sound and color ('starts with /p/, yummy, round—pizza!') while kids guess!"),
                ("Partner Favorite Letter", .teamwork, 2, "Tell a neighbor the first letter of your name and draw it gently in the air for them!")
            ]
        ),
        makePack(
            packId: "store-prek-numbers",
            productID: packPreKNumbers,
            name: "Count, Sort & Shape Games",
            subtitle: "10 playful early-math counting & shape sparks for Pre-K & K",
            fallbackPrice: "$1.99",
            iconName: "circle.hexagongrid.fill",
            ageBands: [.earlyChildhood],
            items: [
                ("Count & Jump to 10", .movement, 2, "Count slowly from 1 to 10 with 10 bunny hops, then count backward 5-4-3-2-1 BLAST OFF like a rocket ship!"),
                ("Shape Scavenger Point", .creative, 2, "Stay in your spot and point to something shaped like a circle, then a square, then a rectangle around our room!"),
                ("Finger Flash Match", .teamwork, 2, "Teacher flashes 1 to 5 fingers for 2 seconds—show the same number on your fingers and tap elbows with a friend who matches!"),
                ("Big & Small Opposites", .movement, 2, "Stretch tall like a giant giraffe when teacher says BIG, and curl up tiny like a ladybug when teacher says SMALL!"),
                ("Clap the Pattern", .movement, 2, "Start a simple AB pattern (clap, tap head, clap, tap head) and let the class keep the pattern going together!"),
                ("Sort by Color Stand-Up", .teamwork, 3, "Stand up and wave if you're wearing blue... now red... now sneakers! Count how many friends stood up each round!"),
                ("Monster Eyes Count", .creative, 3, "Draw a silly monster with 3 eyes, 2 horns, and 4 feet on your paper or whiteboard—count every part with a neighbor!"),
                ("Step-Count to the Rug", .teamwork, 2, "Predict together: how many giant bear steps does it take teacher to walk across the rug? Count every step aloud!"),
                ("Two-Hand Five", .teamwork, 2, "Show 5 fingers using BOTH hands (like 3 and 2, or 4 and 1)—look at a neighbor to see if they made 5 a different way!"),
                ("Air-Draw Shapes Song", .creative, 2, "Trace a round circle, a 3-sided triangle, and a 4-corner square big in the air while counting each side out loud!")
            ]
        ),

        // --- GRADES 3–5 ---
        makePack(
            packId: "store-g35-indoor",
            productID: packG35Indoor,
            name: "Indoor Recess Strategy Games",
            subtitle: "8 clever, zero-prep indoor recess games for Grades 3–5",
            fallbackPrice: "$0.99",
            iconName: "checkerboard.rectangle",
            ageBands: [.upperElementary],
            items: [
                ("Heads Up 7-Up Quick Round", .teamwork, 5, "Play one crisp 3-minute round of classic Heads Up 7-Up—switch pickers fast so everyone stays energized!"),
                ("Silent Speed Ball", .teamwork, 5, "Toss a soft ball around the room in total silence—add fun rules like 'left hand only' or 'stand on one foot to catch'!"),
                ("20 Questions Classroom Edition", .creative, 4, "One student thinks of a famous animal, food, or book character while the class collaborates on smart yes/no questions to solve it!"),
                ("Categories Lightning Round", .teamwork, 4, "Pick a category (fruits, states, animals, sports) and bounce around the room—no repeats! How high can our class streak go?"),
                ("Invisible Tug-of-War Mime", .movement, 3, "Split into two sides and mime a dramatic slow-motion tug-of-war—teacher calls who starts winning and who pulls back!"),
                ("Paper-Cup or Pencil Tower", .teamwork, 5, "At each table, use only supplies already on your desk (books, folders, pencils) to engineer the tallest freestanding structure in 3 minutes!"),
                ("Word Association Sprint", .creative, 3, "Teacher says 'ocean' → next student says 'whale' → next says 'giant'—zoom around 15 students without pausing more than 3 seconds!"),
                ("Four-Corners Trivia", .movement, 4, "Assign A/B/C/D to the 4 corners and ask 3 fun trivia questions (science, geography, or books)—walk swiftly to your answer corner!")
            ]
        ),
        makePack(
            packId: "store-g35-mindful",
            productID: packG35Mindful,
            name: "Focus Reset & Chill Breaks",
            subtitle: "8 low-cringe focus, stretch & calm-down resets for Grades 3–5",
            fallbackPrice: "$0.99",
            iconName: "wind",
            ageBands: [.upperElementary],
            items: [
                ("5-4-3-2-1 Grounding Scan", .creative, 2, "Silently notice 5 things you see, 4 things you feel (chair, floor), 3 sounds you hear, 2 smells, and 1 thing you're grateful for."),
                ("Shoulder Drop & Neck Roll", .movement, 2, "Tighten fists and shrug shoulders hard for 4 seconds, then drop everything loose and roll your shoulders back 5 slow times."),
                ("60-Second Silent Doodle", .creative, 3, "Set the timer for 60 quiet seconds and doodle calm patterns (spirals, waves, geometric shapes) on a scratch corner to clear mental clutter."),
                ("Eye-Rest 20-20-20", .movement, 2, "Give tired eyes a break from screens and books: look far across the room or out a window for 20 full seconds while breathing slowly."),
                ("Triangle Breath", .movement, 2, "Trace a triangle on your desk: inhale slowly up side 1 (4 sec), hold across side 2 (4 sec), exhale down side 3 (4 sec)—repeat 3 times."),
                ("One-Word Check-In", .teamwork, 2, "Show a thumb check (up/side/down) and whisper one word to your table partner describing your focus level right now."),
                ("Wrist & Finger Stretch", .movement, 2, "Shake out writing hands, gently stretch fingers wide like starbursts, then roll wrists in smooth circles 5 times each way."),
                ("Positive Reset Mantra", .teamwork, 2, "Pick one focus goal for the next block ('Take my time', 'Ask good questions', 'Stay curious') and share it with a seat neighbor.")
            ]
        ),
        makePack(
            packId: "store-g35-stem",
            productID: packG35STEM,
            name: "Quick STEM & Logic Sprints",
            subtitle: "10 brain-teasing math, science & engineering sparks for Grades 3–5",
            fallbackPrice: "$1.99",
            iconName: "atom",
            ageBands: [.upperElementary],
            items: [
                ("Target Number 24 Mini", .teamwork, 4, "Write 4 digits on the board (like 2, 3, 4, 6). Tables race to combine them with +, −, ×, ÷ to hit 24 (or the closest number)!"),
                ("Paper Bridge Challenge", .teamwork, 5, "Using just 1 piece of notebook paper between two books, fold or pleat a bridge strong enough to hold a pencil box or markers!"),
                ("Estimation Jar Pro", .creative, 3, "Estimate how many footsteps wide our classroom is (or how many pages are in a textbook), then test and compare strategies!"),
                ("Which One Doesn't Belong?", .teamwork, 3, "Write 4 numbers (like 9, 16, 25, 43) on the board—pairs argue why ANY ONE of them could be the odd one out using math facts!"),
                ("Mars Survival Top 3", .teamwork, 4, "Your table is heading to Mars and can only pack 3 everyday items from this classroom—agree on your top 3 and defend your picks!"),
                ("Pattern Crack", .creative, 3, "Put a mystery sequence on the board (2, 6, 12, 20, __ or 1, 1, 2, 3, 5, __) and let pairs crack the rule in 90 seconds!"),
                ("Human Algorithm", .teamwork, 4, "Give teacher step-by-step robot instructions to open a marker and draw a smiley face—teacher follows EVERY word literally!"),
                ("Quick Fraction Fitness", .movement, 3, "Teacher calls a fraction (1/2, 3/4, 2/3). Stand tall if it's greater than 1/2, crouch if less than 1/2, or jump if it's equal!"),
                ("Invention Upgrade", .creative, 4, "Pick an everyday object (backpack, umbrella, lunchbox) and sketch 2 clever engineering upgrades to make it 10× better!"),
                ("Fermi Fun Guess", .teamwork, 3, "Ask a wild estimation question ('How many pizzas could cover our classroom floor?')—tables make a smart guess using multiplication!")
            ]
        ),
        makePack(
            packId: "store-g35-writing",
            productID: packG35Writing,
            name: "Story Sparks & Wordplay",
            subtitle: "10 quick creative writing, vocabulary & improv sparks for Grades 3–5",
            fallbackPrice: "$1.99",
            iconName: "book.pages.fill",
            ageBands: [.upperElementary],
            items: [
                ("Six-Word Story", .creative, 4, "Challenge the class to write a complete story with a beginning, middle, and twist in EXACTLY six words—share 3 favorites!"),
                ("Taboo Word Explain", .teamwork, 4, "One volunteer describes a vocabulary word or topic (like 'volcano' or 'fraction') WITHOUT using 2 obvious clue words while the class guesses!"),
                ("First-Line Hook", .creative, 4, "Give a dramatic opening line ('The locker door swung open, and glowing footprints led down the hall...')—write the next 2 sentences!"),
                ("Synonym Ladder", .teamwork, 3, "Start with a boring word like 'said', 'big', or 'walked' and see how many vivid upgraded synonyms tables can brainstorm in 60 seconds!"),
                ("30-Second Commercial", .creative, 4, "In pairs, invent a dramatic 15-second TV commercial selling a totally ordinary item—like an eraser or a slightly bent paperclip!"),
                ("Perspective Swap", .creative, 3, "Retell a famous fairy tale (like Three Little Pigs or Goldilocks) in 3 sentences from the villain's point of view!"),
                ("No-Letter-'E' Challenge", .teamwork, 3, "Try telling a partner what you ate for breakfast or did at recess WITHOUT using a single word containing the letter 'E'!"),
                ("Comic Caption Contest", .creative, 3, "Sketch a goofy stick-figure scene on the board (a cat driving a bus) and let pairs pitch the funniest one-line caption!"),
                ("Word Chain Alphabet", .teamwork, 3, "Start with any word (e.g., 'planet')—the next student says a word starting with the LAST letter ('tiger' → 'rocket' → 'telescope')!"),
                ("Time-Travel Postcard", .creative, 4, "If you could send a 2-sentence postcard to yourself 5 years from now, what funny reminder or piece of advice would you write?")
            ]
        ),

        // --- ALL ELEMENTARY SEASONAL ---
        makePack(
            packId: "store-seasonal-winter",
            productID: packSeasonalWinter,
            name: "Winter & Holiday Fun",
            subtitle: "10 joyful, inclusive December & winter sparks for all Elementary grades",
            fallbackPrice: "$0.99",
            iconName: "snowflake",
            ageBands: [.earlyChildhood, .earlyElementary, .upperElementary],
            isSeasonal: true,
            items: [
                ("Snowman Freeze", .movement, 3, "Swirl and dance in place like gentle snowflakes—when teacher calls FREEZE, hold your funniest snowman pose for 5 seconds so you don't melt!"),
                ("Pass the Holiday Cheer", .teamwork, 2, "Turn to two classmates and share one fun thing you're excited about this winter or one kind wish for them!"),
                ("Reindeer Prance & Sled Ride", .movement, 3, "Prance in place like speedy reindeer, lean left and right like steering a snow sled, and finish with 5 big pretend snowball tosses!"),
                ("Draw a Silly Gingerbread", .creative, 4, "Sketch a silly gingerbread friend on paper or your whiteboard—add wacky buttons, winter hats, or superhero boots, and give them a fun name!"),
                ("Gift-Wrap Teamwork Mime", .teamwork, 3, "With a partner, silently pretend to wrap a giant mystery gift together: cut paper, tape corners, tie a huge bow, and guess what's inside!"),
                ("Melting Ice Cube Calm", .movement, 2, "Freeze your whole body stiff like a chilly ice cube for 5 seconds—then slowly melt down into a cozy, relaxed puddle as you breathe out."),
                ("Snowy Adventure Story", .creative, 4, "Teacher starts: \"One snowy morning, a friendly penguin tapped on our classroom window...\" Let 5 kids each add one silly sentence!"),
                ("Hot Cocoa Class Cheer", .teamwork, 2, "Celebrate a classmate or helper with a 'Hot Cocoa Cheer'—pretend to pour cocoa, drop in 3 marshmallows, stir, and shout \"SO SWEET!\""),
                ("Invent a Winter Toy", .creative, 4, "With a partner, invent a brand-new winter toy—like a flying snow-scooter or a giggle-powered sled—name it and explain how it works!"),
                ("One-of-a-Kind Snowflake Pose", .movement, 2, "No two snowflakes are the same! Stand up and invent your own balanced star-shaped snowflake pose—hold still for 5 seconds without wobbling.")
            ]
        )
    ]

    static func packs(for ageBands: Set<AgeBand>) -> [StorePackDefinition] {
        guard !ageBands.isEmpty else { return allPacks }
        return allPacks.filter { $0.matches(ageBands: ageBands) }
    }

    static func bundle(for ageBand: AgeBand) -> GradeBundleDefinition? {
        bundles.first { $0.ageBand == ageBand }
    }
}
