import Foundation

enum ActivityCatalog {
    static let builtIn: [ClassroomActivity] = [
        // MARK: Teamwork & Kindness (10)
        ClassroomActivity(
            id: "builtin-compliment-spark",
            title: "Compliment Spark",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Turn to a neighbor and tell them one kind thing they did today or something you like about how they work."
        ),
        ClassroomActivity(
            id: "builtin-silent-lineup",
            title: "Silent Line-Up",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Without talking, work together to line up from shortest to tallest—or by birthday month—using only friendly hand signals!"
        ),
        ClassroomActivity(
            id: "builtin-high-five-train",
            title: "High-Five Train",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Give three classmates you haven't worked with today a gentle high-five and say, \"You're doing great!\""
        ),
        ClassroomActivity(
            id: "builtin-partner-mirror",
            title: "Partner Mirror",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Pair up! Partner A makes slow, silly motions while Partner B copies like a mirror. Switch roles halfway!"
        ),
        ClassroomActivity(
            id: "builtin-thank-you-cheer",
            title: "Thank-You Cheer",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Pick a class helper or classmate to celebrate, then give them a giant rollercoaster or firework cheer together!"
        ),
        ClassroomActivity(
            id: "builtin-table-high-ten",
            title: "Table Team High-Ten",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "At your table, each person shares one fun thing they learned today. When everyone shares, do a team high-ten!"
        ),
        ClassroomActivity(
            id: "builtin-pass-the-smile",
            title: "Pass the Smile",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Pass a giant smile to the classmate next to you—try to keep a straight face until the smile travels all the way around!"
        ),
        ClassroomActivity(
            id: "builtin-group-statue",
            title: "Group Statue",
            category: .teamwork,
            durationMinutes: 4,
            instructions: "In small groups, team up with your bodies to build a frozen statue of a playground slide, a rocket ship, or a friendly dinosaur!"
        ),
        ClassroomActivity(
            id: "builtin-kindness-detective",
            title: "Kindness Detective",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Share one moment today when you spotted a classmate being a good friend, helping out, or trying their very best."
        ),
        ClassroomActivity(
            id: "builtin-tidy-team",
            title: "Two-Minute Tidy Team",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Work together as a class to make our room sparkle before the timer ends—if you finish your spot, ask a neighbor how to help!"
        ),

        // MARK: Movement & Brain Breaks (10)
        ClassroomActivity(
            id: "builtin-animal-parade",
            title: "Animal Parade",
            category: .movement,
            durationMinutes: 2,
            instructions: "Move in your spot like a hopping frog, then a stomping elephant, a waddling penguin, and finally a quiet tiptoe cat!"
        ),
        ClassroomActivity(
            id: "builtin-freeze-statue",
            title: "Freeze Statue",
            category: .movement,
            durationMinutes: 3,
            instructions: "Wiggle, march, and dance in place—when the teacher calls FREEZE, hold your funniest balanced pose for 5 seconds!"
        ),
        ClassroomActivity(
            id: "builtin-shake-out-countdown",
            title: "Shake-Out Countdown",
            category: .movement,
            durationMinutes: 2,
            instructions: "Shake your right hand 8 times, left hand 8, right foot 8, left foot 8—then count down 4, 2, and 1 with a big jump!"
        ),
        ClassroomActivity(
            id: "builtin-simon-says-stretch",
            title: "Simon Says Stretch",
            category: .movement,
            durationMinutes: 3,
            instructions: "Play a quick round of Simon Says with tall tree stretches, toe touches, star jumps, and one-foot balance poses."
        ),
        ClassroomActivity(
            id: "builtin-alphabet-shapes",
            title: "Alphabet Body Shapes",
            category: .movement,
            durationMinutes: 3,
            instructions: "Stand up and shape the letters T, Y, X, C, and O with your arms and body—bonus round: team up with a partner to make an M!"
        ),
        ClassroomActivity(
            id: "builtin-weather-stretch",
            title: "Weather Stretch",
            category: .movement,
            durationMinutes: 2,
            instructions: "Reach high like bright sunshine, sway like breezy trees, patter your fingers like gentle rain, and finish with a big rainbow arc."
        ),
        ClassroomActivity(
            id: "builtin-invisible-jump-rope",
            title: "Invisible Jump Rope",
            category: .movement,
            durationMinutes: 2,
            instructions: "Grab your pretend jump rope! Try 10 regular jumps, 5 backwards jumps, and 5 slow-motion astronaut moon hops."
        ),
        ClassroomActivity(
            id: "builtin-balloon-breathing",
            title: "Balloon Breathing",
            category: .movement,
            durationMinutes: 2,
            instructions: "Hold an imaginary balloon. Breathe in slowly to puff it up big, pause for 2 seconds, then let it deflate with a gentle \"shhh.\""
        ),
        ClassroomActivity(
            id: "builtin-number-hop",
            title: "Number Hop",
            category: .movement,
            durationMinutes: 3,
            instructions: "Teacher calls out a number or quick addition problem (like 3 + 4), and the whole class hops or claps the answer together!"
        ),
        ClassroomActivity(
            id: "builtin-robot-to-ragdoll",
            title: "Robot to Ragdoll",
            category: .movement,
            durationMinutes: 2,
            instructions: "March in place stiff like a shiny robot for 15 seconds, then melt into a floppy, relaxed ragdoll and roll your shoulders."
        ),

        // MARK: Creative & Storytelling (10)
        ClassroomActivity(
            id: "builtin-pass-the-story",
            title: "Pass the Story",
            category: .creative,
            durationMinutes: 4,
            instructions: "Teacher starts: \"One morning, a tiny purple dragon walked into our classroom...\" Let 5 kids each add one silly sentence!"
        ),
        ClassroomActivity(
            id: "builtin-squiggle-doodle",
            title: "30-Second Squiggle",
            category: .creative,
            durationMinutes: 4,
            instructions: "Draw one random squiggle on your paper or whiteboard, then turn it into a brand-new animal, friendly monster, or vehicle!"
        ),
        ClassroomActivity(
            id: "builtin-sound-effects-story",
            title: "Sound Effects Story",
            category: .creative,
            durationMinutes: 3,
            instructions: "As the teacher tells a mini adventure (rainstorm, creaky door, happy puppy), the whole class makes the sound effects together!"
        ),
        ClassroomActivity(
            id: "builtin-silly-invention",
            title: "Silly Invention",
            category: .creative,
            durationMinutes: 3,
            instructions: "With a partner, invent a brand-new machine that helps kids—like a shoe-tying robot or a giggle-powered scooter—and name it!"
        ),
        ClassroomActivity(
            id: "builtin-talking-objects",
            title: "If Objects Could Talk",
            category: .creative,
            durationMinutes: 3,
            instructions: "Turn to a partner and imagine what a classroom pencil, a backpack, or a recess ball would say if it could talk for one minute!"
        ),
        ClassroomActivity(
            id: "builtin-mystery-charades",
            title: "Mystery Object Charades",
            category: .creative,
            durationMinutes: 4,
            instructions: "One student silently acts out using a mystery item (toothbrush, umbrella, pizza slice, telescope) while the class guesses!"
        ),
        ClassroomActivity(
            id: "builtin-shape-spy",
            title: "Hidden Shape Spy",
            category: .creative,
            durationMinutes: 2,
            instructions: "Look around the room and spot three things that look like circles, triangles, or secret smiley faces—share your funniest find!"
        ),
        ClassroomActivity(
            id: "builtin-rhyme-chain",
            title: "Rhyme Time Chain",
            category: .creative,
            durationMinutes: 3,
            instructions: "Start with a word like \"cat\", \"sun\", or \"play\" and bounce around the room seeing how many rhyming words the class can stack!"
        ),
        ClassroomActivity(
            id: "builtin-tiny-superpower",
            title: "Tiny Superpower",
            category: .creative,
            durationMinutes: 3,
            instructions: "If you could have one silly superpower just for today—like talking to squirrels or jumping like a kangaroo—what would you pick?"
        ),
        ClassroomActivity(
            id: "builtin-mood-monster",
            title: "Draw a Mood Monster",
            category: .creative,
            durationMinutes: 5,
            instructions: "Sketch a friendly little monster showing how you feel right now—happy, curious, cozy, or excited—and give it a fun name!"
        )
    ]

    static func allActivities(customActivities: [ClassroomActivity] = []) -> [ClassroomActivity] {
        var result = builtIn
        for custom in customActivities {
            let trimmed = custom.title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            if !result.contains(where: { $0.title.caseInsensitiveCompare(trimmed) == .orderedSame }) {
                result.append(custom)
            }
        }
        return result
    }

    static func activity(named title: String, customActivities: [ClassroomActivity] = []) -> ClassroomActivity? {
        allActivities(customActivities: customActivities)
            .first { $0.title.caseInsensitiveCompare(title) == .orderedSame }
    }

    static func activities(in category: ActivityCategory, customActivities: [ClassroomActivity] = []) -> [ClassroomActivity] {
        allActivities(customActivities: customActivities).filter { $0.category == category }
    }
}
