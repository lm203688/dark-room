extends RefCounted
## Static content for Hidden Ones: The Dark Room.
## Story, cast, six chapters, twenty-four 7x7 silver-gelatine plates and two endings.

const LevelData = preload("res://scripts/level_data.gd")

const LEVELS_PER_CHAPTER := 4
const TOTAL_LEVELS := 24
const OPEN_NEEDED := 4
const GRID := 7
const CELLS := 49

const STORE_COPY := {
	"tagline": "The light remembers what the fire took.",
	"line": "A story-rich picture mystery on Crosskeys Wharf",
}

const CHARACTERS := {
	"edith": {
		"name": "EDITH MARLOW",
		"role": "Glass-plate restorer - Thomas's daughter",
		"bio": "Twenty-nine. In 1899 Edith was fifteen, away at a church school when the Magdalen Ward burned and her father Thomas died inside it. The letter said both her father and her sister Nell were lost. She spent fourteen years learning to mend cracked negatives in a London studio; then a blank plate arrived in a solicitor's envelope stamped with the ward seal and one line in an old man's hand: DEVELOP WHAT THE FIRE KEPT. She crossed the last bridge before the demolition bell.",
		"coat": Color(0.17, 0.10, 0.10),
		"skin": Color(0.94, 0.81, 0.69),
		"hair": Color(0.55, 0.22, 0.12),
		"hat": Color(0.48, 0.12, 0.10),
		"color": Color(0.98, 0.55, 0.40),
	},
	"gideon": {
		"name": "GIDEON SAYRE",
		"role": "Night pressman - Former ward porter",
		"bio": "Sixty-one. Gideon was the porter on duty at the Magdalen Ward the night it burned. He broke the chain on the nursery door with a coal hammer, carried one child out through the ash chute, and told the inquiry he had found no one alive. For fourteen years he has worked the Silverhouse presses by night and kept the cellar beneath them dry. He sent the blank plate to Edith because the demolition crew comes at six.",
		"coat": Color(0.16, 0.19, 0.20),
		"skin": Color(0.86, 0.74, 0.62),
		"hair": Color(0.80, 0.79, 0.74),
		"hat": Color(0.25, 0.27, 0.26),
		"color": Color(0.60, 0.82, 0.88),
	},
	"hester": {
		"name": "DR. HESTER MUNDEN",
		"role": "Physician - Keeper of the Stillborn Ledger",
		"bio": "Forty-four. The Magdalen Ward's resident physician in 1899. Under Aurelian Gorse's hand she signed certificates for infants listed as stillborn who had already been carried out alive, and after the fire she signed the death roll for the whole nursery. Every year since she has written the true names in a private Stillborn Ledger, and every November she brings it to the ruined ward to read aloud to the wharf.",
		"coat": Color(0.14, 0.20, 0.22),
		"skin": Color(0.95, 0.84, 0.74),
		"hair": Color(0.12, 0.11, 0.12),
		"hat": Color(0.08, 0.09, 0.11),
		"color": Color(0.62, 0.88, 0.78),
	},
	"aurelian": {
		"name": "AURELIAN GORSE",
		"role": "Governor of the Silverhouse Trust",
		"bio": "Fifty-five. The Magdalen Ward's young treasurer in 1899, Aurelian sold signed indentures for twenty-nine living infants and wrote them down as stillborn. On the night the ward's photographer threatened to develop the duplicates, a lamp was tipped, the nursery doors were chained, and twenty-seven people died. He is now governor of the trust that is demolishing the Silverhouse at dawn; he still wears the same gold watch chain.",
		"coat": Color(0.15, 0.13, 0.16),
		"skin": Color(0.88, 0.76, 0.64),
		"hair": Color(0.58, 0.56, 0.55),
		"hat": Color(0.10, 0.09, 0.11),
		"color": Color(0.88, 0.72, 0.46),
	},
}

const ENDINGS := {
	"develop": {
		"title": "DEVELOP THE LAST PLATE",
		"sub": "The light remembers what the fire took.",
		"body": "At 5:58 Edith lifts the last smoked plate into the fixing bath. The picture comes up slow and then all at once: a nursery door thrown open, twenty-nine small cribs empty, and Thomas Marlow's own shadow thrown across the threshold as he turned the camera toward the fire. Gideon puts the cellar key in her hand. Behind the last shelf, a woman with a burn-scarred cheek and grey at her temples steps into the red light and says her sister's name. Nell is alive. She has been alive for fourteen years, three feet beneath the darkroom where Edith learned to breathe silver. The wharf bell begins to ring. Dr. Munden reads the Stillborn Ledger from the ward steps, twenty-nine names that were never dead, and Edith hangs the twenty-four developed plates in the Silverhouse windows one row at a time. From the river the whole history shows in the glass like a lantern. Aurelian Gorse orders the demolition winch stopped, but the crowd has already heard the bell and the plates cannot be un-developed. The magistrate's clerk takes the ledgers, the indentures, and Gideon's sworn statement before sunrise. The Silverhouse is not demolished. Its presses are locked as evidence and its darkroom is kept open; every fifth of November Edith develops one new plate for the children who came home, and Nell stands beside her in the red light. The last plate is hung above the door with its name in white chalk. THE NEGATIVE DOES NOT FORGET.",
	},
	"dark": {
		"title": "SMOTHER THE LAST PLATE",
		"sub": "Some negatives wait for a slower light.",
		"body": "At 5:58 Edith lays the last plate face down in its iron box and lowers the lid. The chemical smell of the fixing bath fades; the red lamp goes dark; Gideon turns the key in the cellar door. The demolition crew arrives at six and finds the Silverhouse empty except for a wall of blank glass and an old pressman sweeping the floor. Aurelian Gorse walks the rooms once with his watch chain in his hand and finds nothing he can drown. Edith takes the twenty-four plates north in a hatbox, sewn between blankets, and rents a narrow attic studio in another town where nobody knows the name Magdalen. Hester Munden's ledger goes into the box with them. Nell stays hidden below with Gideon, who promises to keep the cellar dry one more winter, and every evening at dusk Edith develops one more plate in a basin of cold water and hangs it where only the sky can see. One November there will be a slower light, a crowd not paid by the trust, and a magistrate who does not wear Gorse's ring. Until then the plates wait in the dark with their faces turned down, patient as negatives, and the wharf believes its own blank walls. THE SILVER WAITS FOR MORNING.",
	},
}

const CHAPTERS := [
	{
		"num": "I",
		"title": "The Red Lamp",
		"room": "The Silverhouse darkroom - 4:10 a.m.",
		"tint": Color(0.110, 0.055, 0.060),
		"accent": Color(0.98, 0.48, 0.34),
		"intro": [
			["narrator", "The last bridge before Crosskeys Wharf is already strung with the trust's paper lanterns. Above the black river stands the Silverhouse, its windows dark, its presses silent, a demolition winch parked under the loading arm. One lamp burns behind a red blind on the first floor. Fourteen years of dust lie on the stair, and not one print of it has been disturbed."],
			["edith", "My father mixed his silver bath in this room the winter the Magdalen Ward burned. They told me Thomas Marlow died in the fire and my sister Nell died with him. A solicitor in London sent me a blank glass plate last week, stamped with the ward seal, and a line in a hand I did not know: DEVELOP WHAT THE FIRE KEPT."],
			["gideon", "Miss Marlow. I am Gideon Sayre. I worked the presses by night in 1899 and I have kept this room red every night since. Your father hid twenty-four smoked plates behind the dead cabinet before the roof came down. I could not develop them alone, and I could not let the trust find them whole."],
			["edith", "Then keep the blind down, Mr. Sayre, and lock the street door. A silver plate hides its picture in a mist of halides. Each row and column of light tells how many squares have been exposed, in what runs. If the clues are true, the picture cannot come out any other way."],
		],
		"choice": {
			"prompt": "Behind the fourth plate lies a child's leather mitten, smoke-blackened and wrapped in a strip of nursery linen. Under it, the dead cabinet opens on a narrow shaft into the wall. Above the darkroom the old red lamp still works, and its light carries all the way to the street if you unhood it; the blinds are drawn, and no one on the wharf knows anyone is inside.",
			"left": {
				"label": "UNHOOD THE RED LAMP",
				"desc": "Open the red blind and let the safelight throw its warning across Crosskeys Wharf. Anyone awake on the river will see that the Silverhouse darkroom is working again.",
			},
			"right": {
				"label": "KEEP THE RED LAMP HOODED",
				"desc": "Leave the blind down and work in the small glow of the bench lamp. No passer-by will see a light, and Aurelian Gorse's night watchman will report an empty building.",
			},
		},
		"outro": {
			"develop": [
				["gideon", "The blind is up. Look at the wharf - a barge crew has stopped rowing. They remember that lamp. Your father used it to warn the river whenever the ward's bell got out of time."],
				["narrator", "The red lamp throws a long bar of colour across the wet cobbles. Somewhere below, a door opens and shuts, and footsteps begin to come up the wharf."],
			],
			"dark": [
				["gideon", "Be still. The night watchman is on the bridge. If he sees red through the window he will send for the trust before we have four plates in the bath."],
				["narrator", "You listen to the boots pass the door and fade toward the winch. The small bench lamp hisses softly over the tray, and the first plate begins to show its picture in the dark."],
			],
		},
	},
	{
		"num": "II",
		"title": "The Glass Ward",
		"room": "The Magdalen Ward corridor - 4:35 a.m.",
		"tint": Color(0.075, 0.090, 0.125),
		"accent": Color(0.74, 0.78, 0.98),
		"intro": [
			["narrator", "Across the yard the Magdalen Ward stands roofless, its windows empty, its corridor swept clean by fourteen winters. The trust has left a plaque on the gate: TWENTY-SEVEN LOST, LAMP MISADVENTURE, 5 NOVEMBER 1899. Behind the first plate, hidden in the darkroom's file drawer, is a map of this corridor with one word inked beside the nursery door: CHAINED."],
			["edith", "A lamp misadventure. The plaque does not say why the fire brigade took forty minutes to reach a ward inside the same yard as its own pump. Mr. Sayre, you were here that night. Where were the doors barred, and who had the key?"],
			["gideon", "The lower doors were barred with iron and a padlock when I came up from the press room. I broke one chain with a coal hammer and carried one child out through the ash chute. The other chain I never touched. The fire was already on the stair."],
			["hester", "And I signed the roll that said all were lost. I am Hester Munden, who was physician to these mothers. I signed it because Mr. Gorse stood over me with my brother's debt in his hand. Each anniversary I bring my own ledger to this corridor, and each year I have written the names he would not have counted."],
		],
		"choice": {
			"prompt": "The ward's tall round window still holds its iron cross. Behind the window a bell rope hangs from the belfry, cut clean near the top and never repaired. In the yard the night watchman's lantern is moving along the fence; if you ring the ward bell, every house on the wharf will wake and stand at its doors before dawn.",
			"left": {
				"label": "RING THE WARD BELL",
				"desc": "Pull the bell rope and let the empty belfry speak across Crosskeys Wharf. The bell was cut on the night of the fire; those who were children then still look out when it rings.",
			},
			"right": {
				"label": "LEAVE THE BELL SILENT",
				"desc": "Carry the rope to the darkroom and let the ward stay asleep. Gorse's night watchman will hear only the river, and no one will come up the yard until the demolition crews arrive.",
			},
		},
		"outro": {
			"develop": [
				["hester", "That is the first true sound this building has made since the fire. Listen - a shutter on Wharf Lane, another across the water. They are coming to their windows."],
				["narrator", "The bell swings to and fro between the broken rafters, scattering dust and ash into the first grey light. In the yard below, the watchman's lantern turns toward the tower and stops."],
			],
			"dark": [
				["gideon", "Quiet work. The watchman has heard nothing. But there are old men on Wharf Lane who still know that bell, Miss Marlow. They will say they heard it in their dreams."],
				["narrator", "You coil the cut rope and put it in your coat. In the dark window the belfry holds nothing but sky, and the ward keeps its silence like a sealed room."],
			],
		},
	},
	{
		"num": "III",
		"title": "The Cinder Room",
		"room": "The burned nursery - 4:55 a.m.",
		"tint": Color(0.130, 0.075, 0.045),
		"accent": Color(1.00, 0.60, 0.24),
		"intro": [
			["narrator", "The nursery is the only room in the ward with a black ceiling. Fourteen years ago the fire started here, in the corner where a lamp bracket still hangs from one screw. The floor is strewn with charred crib screws. When you lay the ninth plate on its back, your hand comes away coated in fine silver dust that smells of the fire."],
			["edith", "This plate shows a lamp on its side at the foot of the stair. But the burn around it does not come from the lamp. Look - the soot pattern is darkest along the door where the chain hung. The lamp was set beside the door after it was already burning."],
			["gideon", "I saw two men in coats on the stair. They had come in with a handcart of crates marked as linen. When I called out, one of them threw the lamp down the steps and the curtains took it before I could put the fire out."],
			["hester", "They were taking the ward's ledgers out the back while the nursery doors were locked from the corridor. I ran down with my medicine bag, but Gideon had already gone to the ash chute. I did not know who he carried out alive. I was told it was a coal sack."],
		],
		"choice": {
			"prompt": "In the corner of the nursery someone has chalked a fresh circle around the old lamp bracket, and the demolition crew's gas canisters are stacked beside the door. A single match would set this room alight before Gorse's men returned. But the burned door is also the one thing that proves the chain was locked first.",
			"left": {
				"label": "STRIKE A MATCH",
				"desc": "Burn the nursery as the trust claimed it burned, and let the flames take the evidence with the story. A fire at dawn cannot be dismissed as a lamp mistake when the whole wharf is awake.",
			},
			"right": {
				"label": "KEEP THE EVIDENCE COLD",
				"desc": "Leave every charred screw and chain link where it lies. Preserve the room for a court that does not yet exist, and trust the plates to speak instead.",
			},
		},
		"outro": {
			"develop": [
				["gideon", "There is smoke on the stair now. Not ours. Someone saw the ward bell - a barge crew has pulled up to the yard, and they smell fire."],
				["narrator", "The match flares and dies before the first flame takes the old curtain. Outside, voices gather in the arch, and the black ceiling above you begins to drum with a thin cold rain."],
			],
			"dark": [
				["hester", "Leave it cold. If a court ever walks in here, I want them to see the chain where the fire started, not a second fire we built ourselves."],
				["narrator", "You leave the nursery exactly as the fire left it, with the lamp bracket empty and the charred screws lying in circles of ash."],
			],
		},
	},
	{
		"num": "IV",
		"title": "The Silver Bath",
		"room": "The ward archive - 5:15 a.m.",
		"tint": Color(0.065, 0.080, 0.085),
		"accent": Color(0.68, 0.84, 0.80),
		"intro": [
			["narrator", "The archive is a narrow brick room behind the ward's old dispensary. On a steel table sits a crock of fixing bath, glass-stoppered and brown, with a label dated the night of the fire. The trust's surveyors have stacked the ward's bound volumes in the corner, ready to go up in the demolition silt. The thirteenth plate finds a bank draft hidden in the spine of the top book."],
			["edith", "The Silver Bath is still clear. Father mixed enough to fix all twenty-four plates. Look at the draft - twenty-nine infants listed as stillborn, and every one of them sold to a private subscription before the ink was dry."],
			["hester", "My signature is on every certificate. I do not ask to be forgiven for that. I ask to read the true ledger from the ward steps when the wharf wakes, and to be taken to the magistrates with the rest of the names."],
			["gideon", "And Gorse is the one who wrote the subscription list. He paid the ward's debts with it, then profited again when the fire cleared the nursery. He will be at the Loading Arm at six with the demolition order."],
		],
		"choice": {
			"prompt": "The archive leads to the Loading Arm where the demolition winch waits. A single cut of its brake cable would stop the winch before the bell, but the trust's watchman is less than twenty yards away. If the winch stays fixed, Gorse will bring it through the east wall at six exactly.",
			"left": {
				"label": "CUT THE WINCH CABLE",
				"desc": "Climb the Loading Arm and cut the brake cable. The winch will not pull at six, and Gorse will need to send for another engine across the river.",
			},
			"right": {
				"label": "LEAVE THE WINCH READY",
				"desc": "Leave the Loading Arm untouched. If the winch pulls at six, it will pull the ward wall down in front of the crowd — and with the plates hanging in the windows, that will be a public downclosing.",
			},
		},
		"outro": {
			"develop": [
				["gideon", "That cable is cut clean. The winch drum will turn and nothing will move. They will send for a second engine, and that buys us the better part of an hour."],
				["narrator", "The brake cable falls onto the cobbles with a thin ringing sound. On the river, the first barge lanterns are moving toward the wharf."],
			],
			"dark": [
				["edith", "Leave it ready. When the wall comes down at six, I want the whole wharf looking at the plates in the windows while it falls. No one will call it an accident if it happens in daylight."],
				["narrator", "The winch cable hums under its own weight. Beyond the Loading Arm the sky above the river has begun to turn the colour of a developing bath."],
			],
		},
	},
	{
		"num": "V",
		"title": "The Cellar",
		"room": "The plate vault beneath the darkroom - 5:35 a.m.",
		"tint": Color(0.075, 0.060, 0.095),
		"accent": Color(0.86, 0.62, 0.96),
		"intro": [
			["narrator", "Under the Silverhouse the brick vault is dry as a snuff box, shelved to the ceiling with broken plate holders and lead canisters. Your father built it to store negatives away from damp. In the back wall, behind the third shelf, there is a door no one in the trust has ever opened. The seventeenth plate is warm in your hands."],
			["gideon", "Your father made me swear not to tell you until we were all four in the same room. I told you I carried one child out through the ash chute. I gave that child my sister's name and kept her below. She has been alive, Miss Marlow. She has been alive under this floor all along."],
			["edith", "Nell? If my sister is behind that door, why did no one send word in fourteen years? Why let me believe I was the only Marlow left on the river?"],
			["gideon", "Because Gorse had her name on the death roll and a face the fire had marked. If she stepped into a street, he would have had her taken to the county asylum before morning and no magistrate would have questioned him. I kept her alive, and I am not sorry for the cost."],
		],
		"choice": {
			"prompt": "The iron door behind the shelf has not been opened in years. A key hangs from the third plate case on a ribbon your mother's handwriting used to mark: NELL. Through the bricks you can hear the wharf bell just starting to stir. If you open the door now, your sister walks into the red light while Gorse is still upstairs with the trust papers.",
			"left": {
				"label": "OPEN THE CELLAR DOOR",
				"desc": "Unlock the door behind the shelf and call Nell out of the dark. She has waited fourteen years for someone with the family's blood to open it; let her see the plates and the light before Gorse arrives.",
			},
			"right": {
				"label": "KEEP THE CELLAR DOOR SHUT",
				"desc": "Slip the plates under the door to her and keep the key in your pocket. She has been safe in the dark this long; wait until the wharf is awake and Gorse's power is spent.",
			},
		},
		"outro": {
			"develop": [
				["narrator", "The key turns with a sound like a held breath. Behind the door a woman with grey at her temples and one scarred cheek looks up from a chair beside a lamp, a half-mended glove in her hands."],
				["narrator", "A voice from the chair, hoarse and warm: \"You kept the red lamp on, Edie. I could see it under the door every night and I knew one day you would come down the stairs.\""],
			],
			"dark": [
				["gideon", "Then she waits a little longer. She knows the plan, Miss Marlow. She has known it longer than you have."],
				["narrator", "You slide the seventeenth plate through the gap beneath the iron door. On the other side, a hand takes it, and after a moment a faint red glow comes through the crack as she holds it up to the lamp."],
			],
		},
	},
	{
		"num": "VI",
		"title": "The Last Plate",
		"room": "The Silverhouse Loading Arm - 5:52 a.m.",
		"tint": Color(0.100, 0.080, 0.090),
		"accent": Color(1.00, 0.76, 0.48),
		"intro": [
			["narrator", "At ten minutes to six the wharf is grey with a wind off the river. The plates are pinned along the Silverhouse windows, twenty-three silver squares behind glass, and the last one lies in your hands still smoked black. On the Loading Arm, Aurelian Gorse stands beside the winch with the demolition order under his arm and his gold chain shining."],
			["aurelian", "Miss Marlow. Your father was a good hand with a camera and a poor hand with the truth. The ward's fire was a lamp accident, the nursery's dead were buried in a common plot, and this building is coming down at six by the lawful order of the trust. Hand me the plate and I will see there is some provision for your family's name."],
			["edith", "You wrote twenty-nine names as stillborn before you sold them. You chained the nursery door and set the lamp at the stair to cover the crates. My father died carrying these plates out, and you have had fourteen years of our silence. I am not going to buy my name back from you."],
			["hester", "The magistrates are already on the bridge, Mr. Gorse. I telegraphed them at five. They have the Stillborn Ledger and the bank draft. Whatever happens to that last plate, the ward is no longer yours."],
		],
		"choice": {
			"prompt": "5:58 a.m. The last plate lies in the fixing bath at the door of the Loading Arm. The wharf bell is ringing; the barge crews and the magistrates' clerk are standing in the yard; the demolition winch waits on its cut cable. One choice will decide whether the Silverhouse walls come down with the plates inside them or the plates come out into the light before the crowd.",
			"left": {
				"label": "DEVELOP THE LAST PLATE",
				"desc": "Lift the last plate from the bath and hold it up to the dawn. Finish the series in the open, before the wharf, the clerk and Gorse — let every window show its picture at once.",
			},
			"right": {
				"label": "SMOTHER THE LAST PLATE",
				"desc": "Lay the last plate face down in its iron box and let the demolition go forward. Carry twenty-four sealed plates north to a slower court, and keep Nell's location out of Gorse's reach.",
			},
		},
		"outro": {
			"develop": [
				["gideon", "There it is. There is your father's picture, Miss Marlow, and there is the doorway with the chain. Look at the yard - every lantern has turned toward the window."],
				["narrator", "The last plate lifts clear of the bath, silver and certain, and the dawn hits it like a second exposure. Down in the yard the winch goes still and the whole wharf begins to read."],
			],
			"dark": [
				["aurelian", "A wise choice, Miss Marlow. The trust pays for its silence, and the river keeps what it is given."],
				["narrator", "You lay the last plate face down in the iron box. Behind you, Gorse smiles and lifts his hand to the winch; ahead, the grey river carries the first light of a morning that has not seen the truth yet."],
			],
		},
	},
]

const LEVEL_AFTER = [
	"The Wharf Bell is fixed. Behind the plate case a drawer opens on a strip of nursery linen, still smelling of smoke.",
	"The Red Lamp dries. Under it lies a wrapped grocer's bill dated the fifth of November 1899.",
	"A brass key falls out of the plate case. Its teeth are worn to fit the nursery shutter; the tag reads MAGDALEN WARD 2.",
	"The Locked Door comes up out of the tray, keyhole at its centre. In the lower corner, in your father's hand: T. MARLOW, 5 NOV.",
	"The Ward Window appears slowly, a round pane crossed by iron mullions, an empty crib drawn beneath it.",
	"The Chained Seal rises. Hester sets her first true ledger beside it and folds her hands, as if she had waited fourteen years to be asked.",
	"The Narrow Stair dries hard and clear. Gideon lays his palm on the print and does not lift it for a long moment.",
	"The Empty Crib rises: four iron bars and a note in the margin - 29 CRIBS, 29 NAMES, and in another pen: ALL STILLBORN. Hester writes a name under the picture, then another, until her pen runs dry.",
	"The Tipped Lamp comes up dark at the corners. 'It was not an accident,' you say aloud, and the darkroom holds the words like a struck bell.",
	"The Smoke Coil winds up from the stairwell; behind the grain, the outline of a handcart stacked with crates. Somewhere above, the old ward wood creaks.",
	"The Raised Hand is fixed: a palm pressed to the nursery glass from inside, burn marks on two fingertips. Gideon turns away, and Hester stands beside him until he looks back.",
	"The Fire Bucket hangs with its rope cut. In the dark beneath it a small iron door is drawn in silver - the same door cut into the brick behind the third shelf.",
	"The Bank Draft appears: twenty-nine names, each with a red seal and a private subscription, signed at the bottom A. GORSE. Hester reads the names aloud, and you know three of them from school.",
	"The Steamer Ticket dries: passage for an unnamed infant and nurse on the morning boat, paid in full by the trust. Beyond the darkroom the wharf begins to wake.",
	"The False Register dries. Hester closes her own book and sets it beside the plate, two volumes side by side for the first time in fourteen years.",
	"The Two Locks rise, linked by a chain, a woman's fire-marked face faint behind them. You take the key from the plate case and walk down the cellar stair with the lamp held high.",
	"The Hidden Room appears: shelves of negatives behind a brick door, one half-turned face with steady eyes. Behind the wall a hand moves a bolt.",
	"The Locket opens: two sisters' initials cut one above the other, and Nell at fifteen holding you by the hand. In your pocket the locket grows warm and opens with a click.",
	"The Sister dries, her face clear on one side and burned away on the other. On the far side of the door a chair scrapes brick, and a voice murmurs your name.",
	"The Boatman appears, leaning on one oar while a blanketed child grips the gunwale. Gideon says the boatman was his cousin, who rowed the child upriver the night after the fire.",
	"The Bell at Dawn rises with rays around it; below, a gate stands open toward a crowded wharf. Far down the river a cracked church bell begins to answer.",
	"The Open Gate dries, both leaves swung back and a path of light running to the river. Through the broken door you see the yard filling with lanterns.",
	"The Handcart comes up with two high handles; three figures lean into the load - a pressman, a physician, and a girl with a red scarf. You stack the plates in your father's old camera crate.",
	"The Last Plate is ready: a rising sun over a black horizon, one ray reaching down into the dark and becoming a pane of glass. Above the Loading Arm the sky begins to turn; the winch begins to turn.",
]
const LEVEL_STORY = [
	{"name": "The Wharf Bell", "cast": ["edith", "gideon"], "line": ["narrator", "The first plate is a seven-by-seven field of smoked glass. Twenty-three squares must come out of the mist to form its picture. Each row and column lists its runs of silver; as you fill the cells, a bell rises out of the dark."]},
	{"name": "The Red Lamp", "cast": ["edith", "gideon"], "line": ["gideon", "Your father used a red lamp so the picture would not wake before he was ready. Told in runs, the glass cannot lie. Fill only what the numbers prove, mark the rest with a cross, and let the plate come up out of the bath."]},
	{"name": "The Brass Key", "cast": ["edith", "gideon"], "line": ["edith", "A key, and not a ward key - look at the bow. That is a darkroom cabinet key. Father hid these plates in the one place the trust has never thought to search: inside his own blank glass."]},
	{"name": "The Locked Door", "cast": ["edith", "gideon"], "line": ["gideon", "Twenty-three people were counted dead in the ward. The inquest called it a lamp misadventure. Here is the door they drew for the newspaper, with the lock on the outside."]},
	{"name": "The Ward Window", "cast": ["edith", "hester"], "line": ["narrator", "The next plate is dated three days before the fire. A round ward window filled with iron mullions appears behind the glass, an empty crib set neatly beneath it."]},
	{"name": "The Chained Seal", "cast": ["edith", "hester"], "line": ["hester", "I remember that seal. Mr. Gorse ordered it cut for the nursery shutter and told the porters it was to keep the children from wandering at night. He kept the key on his own chain."]},
	{"name": "The Narrow Stair", "cast": ["edith", "hester"], "line": ["narrator", "The seventh plate is all stair, narrow and steep, climbing toward black smoke. At the top a door stands open a hand's width and a small sleeve is caught between door and frame."]},
	{"name": "The Empty Crib", "cast": ["edith", "gideon"], "line": ["gideon", "There were twenty-nine cribs in the nursery and twenty-nine babies on the roll the day before the fire. In the morning the ward reported twenty-nine stillborn and twenty-seven dead. The numbers never fitted, but nobody asked."]},
	{"name": "The Tipped Lamp", "cast": ["edith", "hester"], "line": ["edith", "The lamp is already tipped and burning before the door in this picture is reached. And look - the chain is on the nursery side. Whoever carried the plate out was inside the room when the fire started."]},
	{"name": "The Smoke Coil", "cast": ["edith", "hester"], "line": ["hester", "I was in the dispensary when the stair filled. I heard the chain rattle and I heard Gideon call for a hammer. Then the ceiling came down over the nursery, and every crib was gone."]},
	{"name": "The Raised Hand", "cast": ["edith", "gideon"], "line": ["edith", "A hand pressed to the nursery glass. I know those two fingers - Nell burned them on the stove the winter before I left for school. She was alive in this room when the fire was set."]},
	{"name": "The Fire Bucket", "cast": ["edith", "gideon"], "line": ["gideon", "I broke the chain with a coal hammer and went in with the fire bucket. One child was breathing. I carried her down the ash chute. I told the inquiry the nursery was empty because I did not trust the men asking me."]},
	{"name": "The Bank Draft", "cast": ["edith", "hester"], "line": ["narrator", "A folded bank draft appears in the silver bath, every line sharp. Twenty-nine names are listed as stillborn, each one subscribed by a private party before the ink was dry. At the bottom, a neat clerk's hand has written A. GORSE."]},
	{"name": "The Steamer Ticket", "cast": ["edith", "gideon"], "line": ["gideon", "Those crates on the stair were not linen. They were nursery files going down to the river, and a ticket for a child and a nurse leaving on the morning boat. The fire was to burn the rest of the evidence inside the ward."]},
	{"name": "The False Register", "cast": ["edith", "hester"], "line": ["hester", "Here is the ward's bound Stillborn Register, ruled in columns. I signed it. I signed my name to a lie twenty-nine times because Mr. Gorse held my brother's mortgage and my hospital's lease. I have written the true names in my own book every year since."]},
	{"name": "The Two Locks", "cast": ["edith", "gideon"], "line": ["edith", "Two locks, two keys, both on the nursery door. One was Gorse's. The other is the ward's own seal, kept in the porter's lodge. It is the lock nobody could ever explain."]},
	{"name": "The Hidden Room", "cast": ["edith", "gideon"], "line": ["gideon", "Your father built a plate vault under the darkroom to keep negatives from the river damp. When he brought you in this morning, Miss Marlow, I knew it was time. I have kept one door closed for fourteen years."]},
	{"name": "The Locket", "cast": ["edith", "gideon"], "line": ["narrator", "The eighteenth plate is not smoke-blackened like the others. A silver locket opens in the tray, two sisters' initials cut one above the other. Inside is a picture of you at ten and Nell at fifteen, holding hands on the wharf."]},
	{"name": "The Sister", "cast": ["edith", "gideon"], "line": ["gideon", "I gave her the names of my kin and kept her below. The fire marked one side of her face, and Gorse's physicians had already called her a hopeless case. If she had stepped into the street, she would not have lived to tell anyone what she saw."]},
	{"name": "The Boatman", "cast": ["edith", "gideon"], "line": ["gideon", "My cousin rowed from the ward steps at two in the morning. There was a child wrapped in blankets in the prow. He is dead now, and I am the only man left who can row that picture back."]},
	{"name": "The Bell at Dawn", "cast": ["edith", "aurelian"], "line": ["aurelian", "I did not buy the ward's silence, Miss Marlow. I bought its survival. The trust paid for these buildings for eighteen years. Whatever your father drew behind a smoked glass plate, the ward was freed by that fire, not killed by it."]},
	{"name": "The Open Gate", "cast": ["edith", "hester"], "line": ["hester", "The magistrates have been on the bridge since five. I telegraphed them myself. The ward ledger, the bank draft, the demolition order - once the plates are hanging in the windows, every one of us becomes a witness in the open."]},
	{"name": "The Handcart", "cast": ["edith", "gideon"], "line": ["gideon", "The crate has handled heavier. Twenty-four plates, twenty-four years of dust, and one red lamp. We will carry them out through the yard while the bell is still ringing."]},
	{"name": "The Last Plate", "cast": ["edith", "aurelian"], "line": ["narrator", "The last plate lies face-up in the fixing bath. A rising sun appears on the black horizon, one ray reaching down into the dark. Below the window the whole wharf has turned toward the Loading Arm. It is three minutes to six."]},
]


static func chapter(index: int) -> Dictionary:
	return CHAPTERS[clampi(index, 0, CHAPTERS.size() - 1)]


static func level(ci: int, li: int) -> Dictionary:
	var g := clampi(ci * LEVELS_PER_CHAPTER + li, 0, TOTAL_LEVELS - 1)
	var story: Dictionary = LEVEL_STORY[g]
	var raw: Dictionary = LevelData.LEVELS[g]
	return {
		"index": g,
		"number": int(raw["number"]),
		"name": str(story["name"]),
		"cast": story["cast"],
		"line": story["line"],
		"after": LEVEL_AFTER[g],
		"row_clues": raw["row_clues"],
		"col_clues": raw["col_clues"],
		"solution": str(raw["solution"]),
		"par": int(raw["par"]),
	}


static func scene(ci: int, li: int) -> Dictionary:
	return level(ci, li)


static func speaker_name(sid: String) -> String:
	if sid == "narrator":
		return "THE DARK ROOM"
	if CHARACTERS.has(sid):
		return str(CHARACTERS[sid]["name"])
	return sid.to_upper()


static func speaker_color(sid: String) -> Color:
	if CHARACTERS.has(sid):
		return CHARACTERS[sid]["color"]
	return Color(1.0, 0.62, 0.42)