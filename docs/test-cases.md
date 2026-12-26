# Test cases

Run with: `python3 -m unittest discover tests && python3 run.py test`. For T15 to T17: `python3 run.py shot`.

T1 to T13, T20, T21, T23, T25 to T36 T37 to T63, T69 and T70 press the game's keys, without a window. So do T76 to T85 and T87 to T112. They run in eight parts, five at the same time, in about 50 seconds. Last run: 2026-12-26, on the Mac mini (M6).

| ID | Requirement | Steps | Expected | Result |
|---|---|---|---|---|
| T1 | R1 | Walk, jog, sprint | 1.6, 3.2 and 5.4 metres per second | Pass |
| T2 | R1 | Release all keys | He stands still | Pass |
| T3 | R1 | Turn the camera, press forward | He goes where the camera looks | Pass |
| T4 | R2 | Jump, and press jump again in the air | One jump, about 0.75 m | Pass |
| T5 | R2 | Jump at a thinnai, under a tiled and under a cement porch | He stands on it | Pass |
| T6 | R4 | Follow the lane from start to end | 71 m without getting stuck | Pass |
| T7 | R4 | Sprint and jump in 8 directions, from 10 places | He is still in the lane | Pass |
| T8 | R3 | Turn the camera round at 30 places, also close to walls | Never inside a wall | Pass |
| T9 | R3 | Same as T8 | No wall between camera and boy | Pass |
| T10 | R3 | Move the mouse very far up and down | The camera stops at its limits | Pass |
| T11 | R5 | Compare all houses, measure the bend | Different sizes and colours, no two neighbours alike, more than 10 degrees | Pass |
| T12 | R6 | Read the light settings | Bounce light, glow, haze and a warm sun are on | Pass |
| T13 | R1, R2 | Press the real keys | Each does what the README says | Pass |
| T14 | R7 | `tests/test_run.py`: Mac full, game too big, game hangs | Not started, or stopped | Pass |
| T15 | R7 | Measure while the game draws the lane | Far below the limit | Pass: game 2.4 GB, whole Mac 12.4 GB at most |
| T16 | R8 | Sprint down both streets, by day and by night, drawing as many pixels as 1920 x 1080 | 60 frames per second or more | Pass: 103 to 111 on average, slowest 1% of frames 14.5 to 15.2 ms |
| T17 | R5, R6 | Look at the five pictures | Gopuram in sight, soft warm light, nothing sticking through walls | Pass, one small flaw: O4 |
| T18 | R3 | In a window: click, move the mouse, Esc | Mouse taken, camera turns, mouse free | Pass, tried once with simulated input |
| T20 | R16 | Walk and sprint, and follow both feet | Feet step on the ground, never through it | Pass |
| T21 | R15 | Walk into each of the 19 objects in the street | He is stopped | Pass |
| T22 | R15, R16 | Look at the lane, and at the steps of the boy frame by frame | Nothing broken, natural steps | Pass |
| T23 | R4, R15 | Walk up to the door of all 20 houses | Nothing stands in the way | Pass |
| T24 | R7 | Start with the 26B loaded, with a busy model, and without Ollama | The model leaves first, or the game's memory check decides | Pass: 26.1 GB became 9.8 GB. Busy and no Ollama: automated |
| T25 | R9 | Read sun, moon and lamps at 5:30, dusk and night | Warm sun, blue moon, all 9 street lamps on | Pass |
| T26 | R9 | Go through the evening minute by minute | No jump in the light | Pass |
| T27 | R9 | Switch fast time on, and wait for the end | About 12 minutes per second, stops at 9:30 | Pass |
| T28 | R17, R18 | Read the settings and the shaders | All effects of the list are on | Pass |
| T29 | R20 | Walk from Home Lane to the church door and into the mosque | Nothing in the way | Pass |
| T30 | R20 | Sprint and jump at every edge of the new street, 136 tries | He is still inside | Pass |
| T31 | R21 | Choose each festival, press F | Only its own decorations | Pass |
| T32 | R22 | Kick a football, push a crate | The ball flies much farther | Pass |
| T33 | R22 | Drop a rubber ball and a coconut | Only the ball bounces | Pass |
| T34 | R22 | Look where all loose things are | None fell through the ground | Pass |
| T35 | R18, R22 | Drop a ball in the pool | It floats | Pass |
| T36 | R22 | Land and sprint on each kind of loose thing | He is not thrown up | Pass: it failed first, he flew 800 m high |
| T64 | R17 to R21 | Look at pictures of both streets, three festivals, day and night | Looks right, nothing broken | Pass, small flaws: O7 |
| T37 | R10, R11 | Played with real keys, or read from the running game | Near Amma, [E] offers to talk to her | Pass |
| T38 | R10, R11 | Played with real keys, or read from the running game | [E] starts the talk, and he stands still meanwhile | Pass |
| T39 | R10, R11 | Played with real keys, or read from the running game | Amma's list opens, and L shows and hides it | Pass |
| T40 | R11 | Played with real keys, or read from the running game | Walks to the maligai kadai and takes all three things from the shelves | Pass |
| T41 | R11 | Played with real keys, or read from the running game | Pays Annachi | Pass |
| T42 | R9, R11 | Played with real keys, or read from the running game | Brings the bag home, and dusk falls | Pass |
| T43 | R13 | Played with real keys, or read from the running game | Sits on the thinnai until Appa comes at eight, headlight on, without hitting anybody | Pass |
| T44 | R13 | Played with real keys, or read from the running game | Gets the warm parotta parcel from Appa | Pass |
| T45 | R14 | Played with real keys, or read from the running game | The family eats on the terrace | Pass |
| T46 | R14 | Played with real keys, or read from the running game | Cannot fall off the terrace | Pass |
| T47 | R14 | Played with real keys, or read from the running game | Lies on the paai and looks up at the sky at 9:30 | Pass |
| T48 | R14 | Played with real keys, or read from the running game | After the last words he can walk around again | Pass |
| T49 | R9, R14 | Played with real keys, or read from the running game | T starts the whole evening again | Pass |
| T50 | R11 | Played with real keys, or read from the running game | Before Amma gives the list there is nothing to take | Pass |
| T51 | R12 | Played with real keys, or read from the running game | The top spins best in the green part | Pass |
| T52 | R12 | Played with real keys, or read from the running game | Three throws with [E], let go in the green, then the game ends by itself | Pass |
| T53 | R12 | Played with real keys, or read from the running game | Q leaves the game, and the story goes on without it | Pass |
| T54 | R13 | Played with real keys, or read from the running game | Appa also comes when the shopping took too long, and stops for the boy | Pass |
| T55 | R13 | Played with real keys, or read from the running game | And rides on when the road is free | Pass |
| T56 | R21, R23 | Played with real keys, or read from the running game | All people have something to say, at some festivals something special | Pass |
| T57 | R23 | Played with real keys, or read from the running game | Nobody stands inside a wall | Pass |
| T58 | R23 | Played with real keys, or read from the running game | Neighbours stroll up and down both streets | Pass |
| T59 | R24 | Played with real keys, or read from the running game | Every sound of the town is there | Pass |
| T60 | R24 | Played with real keys, or read from the running game | A jog of one second is 3 to 5 steps on earth, and a porch sounds like stone | Pass |
| T61 | R24 | Played with real keys, or read from the running game | Temple bell, call to prayer, church bell and fireworks at their time, never through each other | Pass |
| T62 | R24 | Played with real keys, or read from the running game | Birds by day, crickets and slow music at night | Pass |
| T63 | R24 | Played with real keys, or read from the running game | M switches the sound off and on | Pass |
| T69 | R25 | Follow every branch of all trees | Four kinds, each bit joined to a thicker one, none bare | Pass |
| T70 | R25 | Look where the branches are | Less than 3% inside a house | Pass |
| T71 | R8, R25 | `python3 run.py shot` with the new trees | Slowest 1% under 16.7 ms | Pass: 13.5 to 15.0 ms |
| T72 | R26 | Every line has a Tamil and an English recording | More than 10 minutes, and the mouth opens in each | Pass |
| T73 | R26, R27 | Talk to Amma in both languages | Other recording, same English subtitle | Pass |
| T74 | R28 | Look at her lips while she speaks | They move, and rest afterwards | Pass. Measured on all lines: the mouth opens together with the loudness of the voice, without delay |
| T75 | R27 | Press Esc and change settings | Game stands still, music and mouse change at once | Pass |
| T76 | R32 | Sprint and jump in 8 directions from 17 places in the temple street | Nobody gets out | Pass, after closing a gap in the wall and the back of the tower |
| T77 | R32, R37 | Walk down the steps of the tank | He stops at the water | Pass |
| T78 | R38 | Something falls next to the koi | They flee, and stay in the water | Pass |
| T79 | R37 | A ball falls into the tank | Splash, and it floats | Pass |
| T80 | R31, R33 | As T76, from 23 places in bazaar, main road and alley | Nobody gets out | Pass, after closing two gaps |
| T81 | R31 to R33 | Walk once around the whole town | Home again, never stuck | Pass: 49 seconds of sprinting |
| T82 | R43 | Open the page Controls | Every key is there | Pass |
| T83 | R43 | Change a key, take a key that is in use, press Esc, go back to the first keys | Works at once, the two keys change places | Pass |
| T84 | R42 | Open the start menu without a saved game | Clock and boy stand still, Continue is grey | Pass |
| T85 | R42 | New game; then save and continue at each of the 7 steps | Everything stands where it was | Pass |
| T86 | R41, R51 | `python3 run.py shot`: all five streets, day and night, at double speed | Slowest 1% under 16.7 ms | Pass: 11.4 to 15.8 ms with all people and shops, after the water got its own sun |
| T87 | R45, R51 | Look at a shop in the morning, by day and while you look | People have their own day, and nobody appears before your eyes | Pass |
| T88 | R45 | Go through the days of the story | Festivals on their dates of 2002 | Pass |
| T89 | R46 | New game | Bus stop, Karthi, later he stands in the lane | Pass |
| T90 | R46 | Open the haunted house before and after the dare | Only after it | Pass |
| T91 | R46 | Lamp, mirror, plate; walk against every wall | Only in this order, and nobody gets out | Pass |
| T92 | R46 | Show the plate to the professor | Then Appa may come | Pass |
| T93 | R47 | Oil bath, sweet, 4:30 | The star falls, then it is morning | Pass |
| T94 | R48 | Chew next to Paati, stop, chew again | The past waits with the last bite and goes on with the next | Pass |
| T95 | R47 | Milkman, then the crater | The stranger with the comb, the end of part two | Pass |
| T96 | R45 | Go on after 9:30 PM | The next morning, 6:30 | Pass |
| T97 | R48 | Buy without money; eat six sweets | Nothing is sold; stomach ache | Pass |
| T98 | R48, R50 | Go through all memories | Every word belongs to a figure and a time | Pass |
| T99 | R49 | Play part three: news, watchman, two memories, cow, barber, photograph, professor | Every step leads to the next one | Pass |
| T100 | R49 | Come to each of the three places before nine | The power is cut, somebody is gone, the past shows the habit, the next day begins | Pass |
| T101 | R49 | Answer the four questions in the notebook, the first one wrong | A wrong answer does not count | Pass |
| T102 | R49 | Portrait, key without and with a sweet, cloth, bait | The fish wants something sweet; he can reach it from the steps | Pass |
| T103 | R49 | Compare each line of the memories with its recording, in both languages | It ends before the next one begins | Pass, after moving seven lines |
| T104 | R49 | Run in the hall | He hears it, and it begins again behind the chair | Pass |
| T105 | R49 | Walk along the wall, cover the mirror, run past him | The door is locked | Pass |
| T106 | R49 | Go to the police | Morning, the end, Christmas Eve | Pass |
| T107 | R49 | Look for the dead after the end | They are gone, and people speak of what happened | Pass |
| T108 | R37 | Look which sun each camera sees | Only the water mirrors see the copy without shadows | Pass |
| T109 | R39 | Set the clock to sunrise, noon and evening | Mist lies on the water in the morning and evening, not at noon | Pass |
| T111 | R30 | Look at the corners of a box without rounded edges | Each knows which way it faces, so the plaster has no streaks | Pass |
| T112 | R30 | Look behind every town house | A door, a window or a pilaster, no bare box | Pass |
| T113 | R42 | In a window: New game, walk to Karthi, talk with E, back to the menu, Continue, twice | The story goes on, and the boy stands where he was | Pass |
| T110 | R29 | Look at the neighbours who chat | Three pairs, close together, never both speaking at once | Pass |
| T114 | R52 | Set up all 45 steps with a goal and compare the circle with the street, the person or the memory of that step | The right place everywhere; only the street at the three searches | Pass |
| T115 | R52 | Tab, walk, Tab, L, Tab, and a talk | Shows, moves along, hides, changes places with the notebook, closes in a talk | Pass |
| T116 | R52 | Talk to Karthi at the bus stop | The map opens by itself with home circled, and the key stays under the goal | Pass |
| T117 | R52, R42 | Continue a saved game | The map opens by itself | Pass |
| T118 | R53 | Look from 20 places in each of three streets towards the great tower | Free view from half of them in the temple street and the bazaar, and from 4 in Home Lane | Pass |
| T119 | R53 | Count the rice plants | The field is full, with open water between the plants | Pass |
| T120 | R53 | Compare pictures by day, at dusk and at night with the photographs | Tower golden at night, rice green, water shines, wires and palms in every street | Pass |
| T121 | R54 | Read the colours and terrace walls of all houses | At least 15 strong colours and 8 walls with diamonds | Pass |
| T122 | R54 | Look for the iron gates, and shoot a ray through each | At least 5, and all closed | Pass |
| T123 | R54 | Compare pictures by day and at night with the photographs | Walls, gates, shades and rain marks as in the photographs | Pass |
| T65 | R10 to R14 | Look at 19 pictures of the whole evening | Everything readable, faces visible, nothing in front of the camera | Pass, after moving the terrace camera out of the neem tree |
| T66 | R8 | Sprint down both streets in a window of 1920 x 1080 with screen sync, by day and by night | No late frame | Pass: 101 to 103 on average, slowest 1% 14.4 to 15.4 ms, slowest frame 16.7 ms |
| T67 | R24 | Measure each sound file | Not silent, not clipped, loops without a jump | Pass. Nobody has listened yet |
| T68 | R24 | Listen to it | Pleasant, not too loud | Not run: this is for you |
| T19 | R1, R3 | Play it by hand | Walking and camera feel good | Not run: this is for you |

T3 to T9 were also run on copies with a fault put in: no walls, no camera collision, double jump, camera ignored. The matching tests failed, as they should.
