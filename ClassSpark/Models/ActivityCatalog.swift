import Foundation

enum ActivityCatalog {
    // MARK: - Pre-K & Kindergarten Starter Sparks (24: 8 per category)
    static let earlyChildhoodBuiltIn: [ClassroomActivity] = [
        // Teamwork & Kindness (8)
        ClassroomActivity(
            id: "prek-buddy-wave",
            title: "Friendly Buddy Wave",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Turn to two friends near you, give them a big smiley wave, and say, \"Hi friend, I'm glad you're here!\"",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-helping-hands",
            title: "Helping Hands High-Five",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Hold up your helping hands! Give a gentle butterfly high-five to your neighbor and thank them for being a kind friend.",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-circle-clap",
            title: "Pass the Happy Clap",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Sit in a circle and pass one giant clap all the way around—see if our whole class can keep the rhythm going!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-tidy-train",
            title: "Choo-Choo Tidy Train",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Chug like a little helper train around your area to put away toys, crayons, or chairs—toot-toot when your spot sparkles!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-copycat-friends",
            title: "Silly Copycat",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Face a partner! One friend wiggles their nose, pats their head, or waves slow—the other friend copies just like a puppy!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-rainbow-cheer",
            title: "Class Rainbow Cheer",
            category: .teamwork,
            durationMinutes: 1,
            instructions: "Celebrate a classmate or our whole class! Sweep both arms up in a giant rainbow arc and shout, \"Way to go!\"",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-share-a-smile",
            title: "Magic Pocket Smile",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Pretend to pull a giant sparkly smile out of your pocket, put it on your face, and toss a pretend smile to a friend!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-quiet-line",
            title: "Tiptoe Mouse Line-Up",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Work together like tiny quiet mice to tiptoe to the rug or line without waking the sleeping classroom bear!",
            ageBands: [.earlyChildhood]
        ),

        // Movement & Brain Breaks (8)
        ClassroomActivity(
            id: "prek-bunny-hops",
            title: "Little Bunny Hops",
            category: .movement,
            durationMinutes: 2,
            instructions: "Put up your bunny ears and do 5 tiny hops, 3 giant kangaroo hops, and then curl up cozy like a sleeping kitten!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-head-shoulders",
            title: "Fast & Slow Shoulders",
            category: .movement,
            durationMinutes: 2,
            instructions: "Touch your head, shoulders, knees, and toes—first super slow like a sleepy sloth, then zippy fast like a buzzing bee!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-popcorn-pop",
            title: "Popcorn Poppers",
            category: .movement,
            durationMinutes: 2,
            instructions: "Squat down tiny like popcorn seeds in a pot. Sizzle... sizzle... POP! Jump up big with star arms three times!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-color-march",
            title: "Color Spot March",
            category: .movement,
            durationMinutes: 2,
            instructions: "March in place! When the teacher calls a color—like RED or BLUE—point to something that color in the room and freeze!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-butterfly-wings",
            title: "Butterfly Wing Stretch",
            category: .movement,
            durationMinutes: 2,
            instructions: "Spread your arms wide like bright butterfly wings. Flap up high to the sky, float side to side, and land gently on a flower.",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-flower-breath",
            title: "Smell the Flower Breath",
            category: .movement,
            durationMinutes: 2,
            instructions: "Pretend to hold a pretty flower in one hand and a birthday candle in the other. Sniff the flower in... blow the candle out!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-elephant-stomp",
            title: "Big Elephant, Tiny Ant",
            category: .movement,
            durationMinutes: 2,
            instructions: "Swing your arm like an elephant trunk and take 5 big heavy stomps—now shrink down and take 10 tiny ant steps!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-freeze-wiggles",
            title: "Wiggle & Statue Freeze",
            category: .movement,
            durationMinutes: 2,
            instructions: "Shake out your hands, wiggle your knees, and dance in your spot—when teacher claps twice, freeze like a silly statue!",
            ageBands: [.earlyChildhood]
        ),

        // Creative & Storytelling (8)
        ClassroomActivity(
            id: "prek-animal-voices",
            title: "Mystery Animal Sounds",
            category: .creative,
            durationMinutes: 2,
            instructions: "Teacher names an animal (duck, lion, frog, puppy) and the whole class shows the animal's sound and silly face together!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-magic-box",
            title: "What's in the Magic Box?",
            category: .creative,
            durationMinutes: 3,
            instructions: "Pretend to open an invisible box in front of you! Mime pulling out a surprise (a giant ice cream cone, a puppy, a hat) while friends guess.",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-shape-draw",
            title: "Air-Draw Big Shapes",
            category: .creative,
            durationMinutes: 2,
            instructions: "Use your pointer finger like a magic crayon to draw a giant circle, a tall triangle, and a smiley sun right in the air!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-silly-hat",
            title: "Pretend Silly Hat",
            category: .creative,
            durationMinutes: 2,
            instructions: "Put on an imaginary hat—a firefighter helmet, a sparkly crown, or a chef hat—and show your neighbor what you can do!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-story-bear",
            title: "Where Did Teddy Go?",
            category: .creative,
            durationMinutes: 3,
            instructions: "Teacher starts: \"Teddy Bear went on a trip and saw a...\" Let 4–5 kids shout out silly things Teddy saw along the way!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-weather-band",
            title: "Classroom Weather Band",
            category: .creative,
            durationMinutes: 2,
            instructions: "Make a weather song together! Rub hands for whooshing wind, tap fingers on knees for pitter-patter rain, and clap once for thunder!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-color-doodle",
            title: "Favorite Color Creature",
            category: .creative,
            durationMinutes: 3,
            instructions: "Pick your favorite crayon or marker and draw a silly round monster using mostly that one color—give it big happy eyes!",
            ageBands: [.earlyChildhood]
        ),
        ClassroomActivity(
            id: "prek-i-spy-color",
            title: "Rainbow I-Spy",
            category: .creative,
            durationMinutes: 2,
            instructions: "Play two super quick rounds of I-Spy using bright colors or big shapes right inside our classroom!",
            ageBands: [.earlyChildhood]
        )
    ]

    // MARK: - Grades 1–2 Starter Sparks (30: 10 per category — original v1.0 catalog)
    static let builtIn: [ClassroomActivity] = [
        // Teamwork & Kindness (10)
        ClassroomActivity(
            id: "builtin-compliment-spark",
            title: "Compliment Spark",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Turn to a neighbor and tell them one kind thing they did today or something you like about how they work.",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-silent-lineup",
            title: "Silent Line-Up",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Without talking, work together to line up from shortest to tallest—or by birthday month—using only friendly hand signals!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-high-five-train",
            title: "High-Five Train",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Give three classmates you haven't worked with today a gentle high-five and say, \"You're doing great!\"",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-partner-mirror",
            title: "Partner Mirror",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Pair up! Partner A makes slow, silly motions while Partner B copies like a mirror. Switch roles halfway!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-thank-you-cheer",
            title: "Thank-You Cheer",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Pick a class helper or classmate to celebrate, then give them a giant rollercoaster or firework cheer together!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-table-high-ten",
            title: "Table Team High-Ten",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "At your table, each person shares one fun thing they learned today. When everyone shares, do a team high-ten!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-pass-the-smile",
            title: "Pass the Smile",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Pass a giant smile to the classmate next to you—try to keep a straight face until the smile travels all the way around!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-group-statue",
            title: "Group Statue",
            category: .teamwork,
            durationMinutes: 4,
            instructions: "In small groups, team up with your bodies to build a frozen statue of a playground slide, a rocket ship, or a friendly dinosaur!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-kindness-detective",
            title: "Kindness Detective",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Share one moment today when you spotted a classmate being a good friend, helping out, or trying their very best.",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-tidy-team",
            title: "Two-Minute Tidy Team",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Work together as a class to make our room sparkle before the timer ends—if you finish your spot, ask a neighbor how to help!",
            ageBands: [.earlyElementary]
        ),

        // Movement & Brain Breaks (10)
        ClassroomActivity(
            id: "builtin-animal-parade",
            title: "Animal Parade",
            category: .movement,
            durationMinutes: 2,
            instructions: "Move in your spot like a hopping frog, then a stomping elephant, a waddling penguin, and finally a quiet tiptoe cat!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-freeze-statue",
            title: "Freeze Statue",
            category: .movement,
            durationMinutes: 3,
            instructions: "Wiggle, march, and dance in place—when the teacher calls FREEZE, hold your funniest balanced pose for 5 seconds!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-shake-out-countdown",
            title: "Shake-Out Countdown",
            category: .movement,
            durationMinutes: 2,
            instructions: "Shake your right hand 8 times, left hand 8, right foot 8, left foot 8—then count down 4, 2, and 1 with a big jump!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-simon-says-stretch",
            title: "Simon Says Stretch",
            category: .movement,
            durationMinutes: 3,
            instructions: "Play a quick round of Simon Says with tall tree stretches, toe touches, star jumps, and one-foot balance poses.",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-alphabet-shapes",
            title: "Alphabet Body Shapes",
            category: .movement,
            durationMinutes: 3,
            instructions: "Stand up and shape the letters T, Y, X, C, and O with your arms and body—bonus round: team up with a partner to make an M!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-weather-stretch",
            title: "Weather Stretch",
            category: .movement,
            durationMinutes: 2,
            instructions: "Reach high like bright sunshine, sway like breezy trees, patter your fingers like gentle rain, and finish with a big rainbow arc.",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-invisible-jump-rope",
            title: "Invisible Jump Rope",
            category: .movement,
            durationMinutes: 2,
            instructions: "Grab your pretend jump rope! Try 10 regular jumps, 5 backwards jumps, and 5 slow-motion astronaut moon hops.",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-balloon-breathing",
            title: "Balloon Breathing",
            category: .movement,
            durationMinutes: 2,
            instructions: "Hold an imaginary balloon. Breathe in slowly to puff it up big, pause for 2 seconds, then let it deflate with a gentle \"shhh.\"",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-number-hop",
            title: "Number Hop",
            category: .movement,
            durationMinutes: 3,
            instructions: "Teacher calls out a number or quick addition problem (like 3 + 4), and the whole class hops or claps the answer together!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-robot-to-ragdoll",
            title: "Robot to Ragdoll",
            category: .movement,
            durationMinutes: 2,
            instructions: "March in place stiff like a shiny robot for 15 seconds, then melt into a floppy, relaxed ragdoll and roll your shoulders.",
            ageBands: [.earlyElementary]
        ),

        // Creative & Storytelling (10)
        ClassroomActivity(
            id: "builtin-pass-the-story",
            title: "Pass the Story",
            category: .creative,
            durationMinutes: 4,
            instructions: "Teacher starts: \"One morning, a tiny purple dragon walked into our classroom...\" Let 5 kids each add one silly sentence!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-squiggle-doodle",
            title: "30-Second Squiggle",
            category: .creative,
            durationMinutes: 4,
            instructions: "Draw one random squiggle on your paper or whiteboard, then turn it into a brand-new animal, friendly monster, or vehicle!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-sound-effects-story",
            title: "Sound Effects Story",
            category: .creative,
            durationMinutes: 3,
            instructions: "As the teacher tells a mini adventure (rainstorm, creaky door, happy puppy), the whole class makes the sound effects together!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-silly-invention",
            title: "Silly Invention",
            category: .creative,
            durationMinutes: 3,
            instructions: "With a partner, invent a brand-new machine that helps kids—like a shoe-tying robot or a giggle-powered scooter—and name it!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-talking-objects",
            title: "If Objects Could Talk",
            category: .creative,
            durationMinutes: 3,
            instructions: "Turn to a partner and imagine what a classroom pencil, a backpack, or a recess ball would say if it could talk for one minute!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-mystery-charades",
            title: "Mystery Object Charades",
            category: .creative,
            durationMinutes: 4,
            instructions: "One student silently acts out using a mystery item (toothbrush, umbrella, pizza slice, telescope) while the class guesses!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-shape-spy",
            title: "Hidden Shape Spy",
            category: .creative,
            durationMinutes: 2,
            instructions: "Look around the room and spot three things that look like circles, triangles, or secret smiley faces—share your funniest find!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-rhyme-chain",
            title: "Rhyme Time Chain",
            category: .creative,
            durationMinutes: 3,
            instructions: "Start with a word like \"cat\", \"sun\", or \"play\" and bounce around the room seeing how many rhyming words the class can stack!",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-tiny-superpower",
            title: "Tiny Superpower",
            category: .creative,
            durationMinutes: 3,
            instructions: "If you could have one silly superpower just for today—like talking to squirrels or jumping like a kangaroo—what would you pick?",
            ageBands: [.earlyElementary]
        ),
        ClassroomActivity(
            id: "builtin-mood-monster",
            title: "Draw a Mood Monster",
            category: .creative,
            durationMinutes: 5,
            instructions: "Sketch a friendly little monster showing how you feel right now—happy, curious, cozy, or excited—and give it a fun name!",
            ageBands: [.earlyElementary]
        )
    ]

    // MARK: - Grades 3–5 Starter Sparks (24: 8 per category)
    static let upperElementaryBuiltIn: [ClassroomActivity] = [
        // Teamwork & Kindness (8)
        ClassroomActivity(
            id: "g35-count-to-ten",
            title: "Silent Count to 10",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "As a whole class, count from 1 to 10 out loud with no assigned order—if two people speak at once, restart at 1! Read the room together.",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-three-in-common",
            title: "Three Things in Common",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "At your table or in trios, race the clock to find 3 surprising things everyone in your group has in common (skip obvious ones like school!).",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-shoutout-spark",
            title: "Specific Shout-Out",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Give a quick, specific shout-out to a classmate who showed grit, teamwork, or kindness today—name the exact moment you noticed!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-back-to-back-draw",
            title: "Back-to-Back Sketch",
            category: .teamwork,
            durationMinutes: 4,
            instructions: "Pair up! Partner A describes a simple shape combo (house, robot, rocket) using only words while Partner B draws without peeking—then compare!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-two-truths-goal",
            title: "Two Wins & One Wish",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "With a partner, share two small wins from your week so far and one skill or goal you'd like to level up next.",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-birthday-lineup",
            title: "Silent Alphabetical Line-Up",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "Without making a sound, line up in alphabetical order by first name (or by birthday month & day) using only gestures!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-human-knot-mini",
            title: "Table Handshake Routine",
            category: .teamwork,
            durationMinutes: 3,
            instructions: "With your table team, invent a 4-step silent team celebration (fist bump, snap, wave, spin) you can use after tough challenges!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-60-second-reset",
            title: "60-Second Room Reset",
            category: .teamwork,
            durationMinutes: 2,
            instructions: "Beat the clock as a crew! Clear desks, straighten supplies, and check if any classmate needs an extra hand before time runs out.",
            ageBands: [.upperElementary]
        ),

        // Movement & Brain Breaks (8)
        ClassroomActivity(
            id: "g35-cross-crawl",
            title: "Cross-Brain Tap",
            category: .movement,
            durationMinutes: 2,
            instructions: "Stand up and tap your right elbow to your left knee, then left elbow to right knee for 20 reps—bonus: touch nose with one hand, ear with the other, and switch!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-rock-paper-cheer",
            title: "Rock-Paper-Scissors Tournament",
            category: .movement,
            durationMinutes: 3,
            instructions: "Play 1 round of Rock-Paper-Scissors with a partner—whoever loses becomes the winner's super-enthusiastic cheer squad for the next round!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-desk-stretch-flow",
            title: "Desk Athlete Reset",
            category: .movement,
            durationMinutes: 2,
            instructions: "Stand behind your chair: 5 sky reaches, 5 slow shoulder rolls backward, 10 calf raises, and 10 seconds balancing on each foot.",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-box-breathing",
            title: "4-4-4-4 Box Breathing",
            category: .movement,
            durationMinutes: 2,
            instructions: "Trace an invisible square in the air: breathe in for 4 counts, hold for 4, breathe out for 4, pause for 4—repeat three times to recharge focus.",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-stand-if-true",
            title: "Stand Up If…",
            category: .movement,
            durationMinutes: 3,
            instructions: "Teacher calls prompts (\"Stand up if you like pineapple on pizza\", \"if you read a book this week\", \"if you play a sport\"). Sit back down fast!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-mirror-leader",
            title: "Spot the Rhythm Leader",
            category: .movement,
            durationMinutes: 3,
            instructions: "One student steps out or closes eyes while the class follows a secret leader changing subtle movements (knee taps, shoulder shrugs). Guesser gets 3 tries!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-invisible-basketball",
            title: "Slow-Mo Sports Replay",
            category: .movement,
            durationMinutes: 2,
            instructions: "Act out sinking a buzzer-beater basket, hitting a home run, or nailing a skateboard trick—in super dramatic slow motion!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-multiplication-jump",
            title: "Mental Math Squat or Clap",
            category: .movement,
            durationMinutes: 3,
            instructions: "Teacher calls a quick math fact (like 6 × 4). Do a tiny hop if the answer is EVEN, or a crisp clap if it's ODD—then call out the product!",
            ageBands: [.upperElementary]
        ),

        // Creative & Storytelling (8)
        ClassroomActivity(
            id: "g35-one-word-story",
            title: "One-Word-at-a-Time Story",
            category: .creative,
            durationMinutes: 3,
            instructions: "Bounce around the room with each person adding just ONE word to build a wild adventure story about a time-traveling backpack!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-unusual-uses",
            title: "10 Uses for a Paperclip",
            category: .creative,
            durationMinutes: 3,
            instructions: "In pairs, brainstorm as many creative, non-ordinary uses for a single paperclip (or rubber band) as you can in 90 seconds—share your wildest one!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-would-you-rather",
            title: "Quick-Pick Debate",
            category: .creative,
            durationMinutes: 3,
            instructions: "Pick a side of the room: Would you rather explore the deepest ocean trench or walk on Mars? Share one smart reason with someone on the other side!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-emoji-movie",
            title: "3-Doodle Book Pitch",
            category: .creative,
            durationMinutes: 4,
            instructions: "Draw 3 tiny icons or symbols on your whiteboard to represent a favorite book or movie—let your table guess the title!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-acronym-challenge",
            title: "Wacky Acronym",
            category: .creative,
            durationMinutes: 3,
            instructions: "Write a 4-letter word like MATH, READ, or TEAM on the board. Pairs invent the funniest brand-new meaning for each letter!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-mini-riddle",
            title: "Two-Minute Logic Riddle",
            category: .creative,
            durationMinutes: 3,
            instructions: "Challenge the room with a quick riddle (e.g., \"What has keys that open no locks and space but no room?\" — a keyboard!) and let tables confer!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-design-mascot",
            title: "Classroom Mascot Sketch",
            category: .creative,
            durationMinutes: 4,
            instructions: "Design a brand-new mascot for our classroom in 2 minutes—include one special superpower that helps students learn!",
            ageBands: [.upperElementary]
        ),
        ClassroomActivity(
            id: "g35-headline-news",
            title: "Breaking News Headline",
            category: .creative,
            durationMinutes: 3,
            instructions: "Imagine today's lesson or recess made the front page of the newspaper! With a partner, write a catchy 6-word breaking news headline.",
            ageBands: [.upperElementary]
        )
    ]

    /// All built-in starter sparks across all 3 Elementary grade bands (78 total).
    static let allBuiltIn: [ClassroomActivity] = earlyChildhoodBuiltIn + builtIn + upperElementaryBuiltIn

    static func builtIn(for ageBands: Set<AgeBand>) -> [ClassroomActivity] {
        guard !ageBands.isEmpty else { return builtIn }
        return allBuiltIn.filter { $0.matches(ageBands: ageBands) }
    }

    static func allActivities(
        ageBands: Set<AgeBand> = [.earlyElementary],
        unlockedStoreActivities: [ClassroomActivity] = [],
        customActivities: [ClassroomActivity] = []
    ) -> [ClassroomActivity] {
        var result = builtIn(for: ageBands)
        for item in unlockedStoreActivities + customActivities {
            let trimmed = item.title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            if !result.contains(where: { $0.title.caseInsensitiveCompare(trimmed) == .orderedSame }) {
                result.append(item)
            }
        }
        return result
    }

    static func activity(
        named title: String,
        ageBands: Set<AgeBand> = Set(AgeBand.allCases),
        unlockedStoreActivities: [ClassroomActivity] = [],
        customActivities: [ClassroomActivity] = []
    ) -> ClassroomActivity? {
        allActivities(
            ageBands: ageBands,
            unlockedStoreActivities: unlockedStoreActivities,
            customActivities: customActivities
        )
        .first { $0.title.caseInsensitiveCompare(title) == .orderedSame }
    }

    static func activities(
        in category: ActivityCategory,
        ageBands: Set<AgeBand> = [.earlyElementary],
        unlockedStoreActivities: [ClassroomActivity] = [],
        customActivities: [ClassroomActivity] = []
    ) -> [ClassroomActivity] {
        allActivities(
            ageBands: ageBands,
            unlockedStoreActivities: unlockedStoreActivities,
            customActivities: customActivities
        )
        .filter { $0.category == category }
    }
}
