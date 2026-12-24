# Charlie Cat: Design Brief

> "Charlie Cat knows where it's at."

Compiled from *Charlie Cat — Design Concept*, *Character Roster*, and *Aesthetics & Rendering*. The visual direction (sections 11–14) is a working direction, not final. Where the source documents disagreed, this brief follows the decisions in [section 16](#16-decisions).

## Contents

1. [Overview](#1-overview)
2. [Principles](#2-principles)
3. [World](#3-world)
4. [Characters](#4-characters)
5. [Relationships, vibe and gossip](#5-relationships-vibe-and-gossip)
6. [Interaction and trouble](#6-interaction-and-trouble)
7. [Buddies, invitations and items](#7-buddies-invitations-and-items)
8. [Mini-games](#8-mini-games)
9. [Cred and the shop](#9-cred-and-the-shop)
10. [Time, session and progression](#10-time-session-and-progression)
11. [Visual direction](#11-visual-direction)
12. [Rendering](#12-rendering)
13. [UI](#13-ui)
14. [Action, sound and cutscenes](#14-action-sound-and-cutscenes)
15. [Business model](#15-business-model)
16. [Decisions](#16-decisions)
17. [Open questions](#17-open-questions)
18. [Next step: the slice](#18-next-step-the-slice)

---

## 1. Overview

Charlie Cat is a relaxing, nostalgic mobile idle RPG about an idealized old neighborhood where nothing really bad ever happens. Charlie, a big black alley cat, does his daily rounds: catching mice, knocking over trash cans, checking in on friends and rivals, and getting into charming trouble.

**Tonal north star: "latchkey kid."** The game evokes an unsupervised, pre-digital neighborhood summer, a nostalgic freedom for a Gen Z audience that never lived it. The game never says this outright. It is the feeling every system is tuned to produce.

| | |
|---|---|
| **Platform** | Mobile |
| **Genre** | Idle RPG |
| **Audience** | Gen Z |
| **Setting** | Modern day that looks like early-to-mid 90s Brooklyn |
| **Look** | Early-to-mid 90s cartoon in modern 3D, with a subtle VHS/CRT feel |
| **View** | Birds-eye / isometric, with special angles for set pieces |
| **Engine** | Godot |
| **Player character** | Charlie |
| **Price** | Free demo, then a one-time purchase (not finalized) |

## 2. Principles

These govern every system. Later sections refer back to them.

### Design pillars

- **No win condition.** Light scoring and mini-games keep it engaging instead.
- **Chill, never stressful.** Charming enough to love, enticing enough to return to, never tense.
- **Everything resolves toward equilibrium.** Relationships, vibe and trouble tilt off-center temporarily and self-correct. Nothing sticks, nothing spirals.
- **Negatives are opt-in, temporary, comedic and telegraphed.** The only real consequences come from commitments the player actively made, such as accepted quests and invites. Ambient play never punishes.
- **Bounded vocabulary, high recombination ("the polyhedron").** A handful of characters, objects and verbs, combined enough ways to stay fresh, not dozens of one-off pieces.

### The Memory Foam Principle

Every consequence system (vibe, individual relationships, ripples between characters, gossip, night-time stakes) shares one texture: it responds to what the player does, then restores itself to a default equilibrium after a period of disuse, roughly a game day for most social effects.

The world does respond, and attentive players can learn to read and anticipate it, so nothing is truly stakeless. But nothing compounds or locks in. Any new system or character reaction should press into the mattress and spring back, not stay dented.

### Nothing bad happens to the player blind

Consequences are flagged before the player commits, never sprung as a surprise penalty. The same rule shapes animation: big moments get a visible wind-up.

### Choice counts

Three to five options is a strong default for varied outcomes, not a hard rule. Yes/no choices are fine, and often better for frequent, fast interactions such as buddy invites and some quest decisions.

## 3. World

### Setting

A retro-modern blend. Phones and the modern day exist, but the visual language stays firmly retro: fire escapes, stoops, chain link, brick, hand-painted signage.

### The shadow layer

The playable world is the *shadow layer* of the human neighborhood: back alleys, back yards, undersides and margins that humans mostly overlook. Main Street, the park and the shops are backdrop and occasional intrusion, never spaces the player directly inhabits.

A good location is animal-scaled, overlooked by humans, and textured with a specific *kind* of mischief or activity. Scenery alone isn't enough.

### Structure

- **One continuous map.** Mostly outdoor streets, yards and rooftops, not discrete loading scenes.
- **Indoors is a vignette.** Restaurant kitchens and living rooms are brief comedic moments, not explorable space. Charlie gets chased out (broom) or lured out (treats): a soft wall, not a hard boundary.
- **Verticality.** Rendered in 3D for flavor (ragdolls, tumbling objects) over simpler 2D/layered logic, which keeps hardware needs low and the trick-space designable.
- **Crossing points.** Upper and lower areas (rooftops, under-porch spaces) are mostly segmented and connect only at specific, learnable points: a ladder, a low fence, a hedge gap. Stacked or transparent layers are avoided (the *Baldur's Gate 3* problem), so the player never sees levels flash on and off.

### Camera

Birds-eye by default, for traversal and legibility. It breaks into a special action angle only for discrete set pieces such as a tunnel crawl or fire escape climb. The angle change itself signals that something special is happening.

### Locations

Illustrative, not exhaustive. The world is meant to keep growing denser.

| Location | Character | Tied to |
|---|---|---|
| **Giovanni's alley** (primary hub) | Behind the Main Street restaurants and bars, where the trash gets left out. Food, mischief, scavenging. | Hugo's business relationship with Giovanni's; Ralph's dumpster schemes |
| **The vacant lot** | Graffiti-covered, with skate ramps, next to warehouses and train tracks | Tabs, Gino |
| **The mechanic's shop** | Source of pipes and scrap metal for schemes and projects | Ralph, Greta |
| **Backyards and garages** | Domestic-scale pockets, closest to the soft-wall human content | |
| **The subway station** | Infrastructure pocket; atmosphere, possibly night content | |
| **The drainage ditch and sewer pipes** | Tunnel-crawl mini-game territory | Greta's "public works" |
| **The woods** | Animal-friendly pocket at similar scale to the rest, not an edge-of-map wilderness | |

### Storefronts and their humans

Giovanni's is on Main Street. The other storefronts are on 39th Ave, the neighborhood's commercial strip, which is deliberately generic Brooklyn and not a named real place. Most humans here and elsewhere are ambient "bumpers": one strong reaction beat (a noise, a startled yelp, a brief chase-off) and no depth beyond that. A handful are recurring and tied to storefronts:

- **Giovanni.** Owns the Italian restaurant on Main Street whose back alley is the primary hub. Gruff but fundamentally fair.
- **The Vietnamese restaurant's shopkeeper's daughter.** Feeds the strays. A warm, reliable ally.
- **The burger joint's teenage employee.** Friendly and easygoing. Likely an easy source of scraps and hangout time.
- **The bougie French café's barista.** Low-key cool, a relatable ally.
- **The French café's owner.** Pretentious and gentrifying, sets traps that always comically fail: "Elmer Fudd as a gentrifying small business owner." The closest thing to a recurring antagonist, never a real threat.
- **The dive bar's back-alley regulars.** Out at night, mostly flavor. PG: no drinking or smoking shown. They may pull out phones to photograph the cool cats, a light form of human attention that could tie into gossip or swag and cred.

New storefronts follow the same pattern: one anchor business, zero to two textured humans tied to it, the rest ambient.

### Map edges

Four boundaries double as scenery and soft barrier: a **highway**, a **barbed-wire fence** past the railroad tracks, a **concrete-walled river**, and **busy Main Street**.

Charlie can walk *along* any edge freely. Trying to cross triggers a small comedic bounce-back: he dashes into the street and scares himself back, dips a paw in the river and retreats, or tries the fence and falls. The boundary stays in character and never reads as an invisible wall.

### Long-term density

Over continual iteration, the neighborhood should become a densely packed world of idly discoverable moments, far more than any player finds in one sitting. Some have a real game function, even just a simple flavor interaction. Many have none. The aim is more *texture*, not more systems.

## 4. Characters

### Cast rules

- **The animals are the focus.** Cats, dogs, a raccoon, rats and mice, crows and others, each a distinct Saturday-morning-cartoon character with a clear silhouette and one defining trait.
- **Named humans are a small handful** (neighborhood kids, friendly adults) who interact with the cats and get real spotlight.
- **Background humans have a persona but no name** (the angry chef, the dinner party ladies, the lawnmower guy). Mostly busybodies minding their own business.
- **No romance layer.** The cast reads as ageless, with roughly "5th grade" energy.
- **Soft stakes.** Most characters want, avoid or react to something small. It makes them relatable without the game being organized around managing them.

### Cast at a glance

| Character | Species | Tier | Function |
|---|---|---|---|
| **Charlie** | Cat | Player | Playable avatar |
| **Cass** | Cat | Core friend circle | Social-stakes moments |
| **Tabs** | Cat | Friend and buddy | Guide to mischief and hidden spots |
| **Hugo** | Bulldog | Core buddy, low-maintenance | Food bribes; loud bark, soft heart |
| **Esther** | Dog | Core buddy | Agility and chase; group-inclusion tension |
| **Gino** | Cat | Limited-availability buddy | Aspirational; skating, karaoke, nightlife |
| **Hector** | Doberman-Shepherd type | Situational buddy | Rescue missions; ambient authority to dodge |
| **Steve** | Crow | Situational buddy | Chaos agent |
| **Ralph** | Raccoon | Rival | Schemes that set up jackpot moments |
| **Lina, Meena, Tina** | Crows | Non-buddy | Gossip and shiny-trading institution |
| **Theophilus** | Owl | Secondary mission-giver | Night content anchor |
| **Flops, Greta, Cameo, Salazar** | Rabbit, badger, fox, snake | Secondary, situational | Specialists |

### Charlie

A big black tomcat: easygoing, lovable, effortlessly cool. Everyone knows Charlie, and Charlie knows everyone. He's a free agent with no owner, treated as a neighborhood resident in his own right.

His defining trait is **availability**, not a strong personality lever. He's always down to help and always down for trouble, an open book who doesn't sweat the little things. The player projects whatever kind of day Charlie is having onto him while he stays visually and characterfully consistent. He is the stable container the player fills, with no arc of his own pulling against their choices.

**Likes:** cheese (straight cheddar, cheese pizza), dairy (milk, ice cream), chicken, tuna fish.

### Cass

A tortoiseshell cat, very extroverted, with a big sense of humor and a big heart. She's the chatterbox who knows everyone. Wears a knit beanie and an ankle bracelet, and can be found knitting on top of a fence.

A little spicy in a friendly way, emotional and internally contradictory. She wants everyone included, but also wants a bit more attention than everyone else, *except* when her mood flips and she wants to be left alone entirely. That makes her the group's emotional weather: vivid, a little unpredictable, and a good source of social-consequence beats such as being stood up, without needing careful management.

**Likes:** colorful thread, flowers, bacon and eggs.

### Tabs

A skater cat, always in walkman-style headphones and cool graphic tees, drawing in a sketchbook with fat-tip markers. "ADHD kid" / "stoner" energy without the drugs or labels: a space shot, a bit introverted, often found in odd out-of-the-way spots. Wacky humor, a bit competitive, eats just about anything, and deeply loyal under the scattered surface.

Tabs doesn't initiate trouble but is always excited to join and knows all the spots. He is the **guide and enabler for Charlie's mischievous side** and a natural gateway to secret routes, hangouts and mischief locations. Also Charlie's skate-contest rival-but-friend.

### Hugo

A big, lazy bulldog who dozes constantly. Kinda dumb, grumpy, slightly older energy. His bark is loud and scary, but he's a total softie. Very loyal to his people and also strongly food-motivated, so treats can bribe him against his own loyalty. Likes chewing bones; tires of a tennis-ball chase quickly.

He's more a lovable fixture than a relationship to manage, and wants to be left alone more often than he wants company. He can still be buddied up with for certain activities.

### Esther

A dog who wants to hang out with the cats. No reason is given; she just does. Whether she's let in is up to them, and Cass has strong opinions. High energy, easily distracted, easily frightened, loves chasing things such as tennis balls, and is drawn to running and jumping activities. The group dynamics are still to be determined.

### Gino

The coolest cat in the neighborhood. Aloof, stylish, ferociously good at skateboarding and karaoke, and ruler of the nighttime alley-cat scene. Everyone wants to know what he's up to and how to impress him. He's genuinely friendly and will pair up for certain things, always on his terms and for his activities.

Gino **inverts the attention dynamic**. With most characters the player chooses how much attention to give; with Gino, the player chases his limited availability. He forms a nightlife cluster with Theophilus (nocturnal) and Cameo (performance).

### Hector

A rule-oriented Doberman-Shepherd type. Not a cop but cop-adjacent, more like a coach. He looks out for everyone, but he's a bit of a show-off and a stickler: universally appreciated, low-key regarded as a narc.

He pairs up for rescue missions, such as saving a character stuck in the sewer. Otherwise he's a roaming soft obstacle or "heat" figure when Charlie is causing a ruckus: friction to dodge, never real punishment.

### Ralph

A raccoon with playfully competitive nerd/over-achiever energy: Wile E. Coyote meets a garage-lab science whiz. Always building plots and contraptions to get into people's trash, playfully destructive, loves making a racket.

His rivalry with Charlie is primarily over food, with a "catch-me-if-you-can" taunting flavor and no real animosity. His contraptions are pre-built jackpot setups to stumble into or exploit.

### The crows

**Lina, Meena and Tina** are sisters and collectively the neighborhood's gossip institution. They know everyone's business, spread rumors, and collect and trade both shinies and secrets. They get upset if startled while perched or if their things are taken, but it's flavor only, with no penalty. The player trades with them but never partners with them.

**Steve** is their goofy little brother: relentlessly silly, flying headlong into the middle of things. His one motivation is impressing his sisters, usually by finding shinies. They mostly avoid him. He's the one crow available as a buddy, for certain activities only.

### Theophilus

An owl rarely seen outside a treehouse that holds an impressive vinyl record collection. Comes out only at night and keeps tabs on what happens while everyone else sleeps. A classic wise owl with a creative flair, and a secondary mission-giver who doesn't compete with the daytime attention economy.

### Secondary cast

These characters sit outside the daily attention economy and surface for scenarios or mini-games tied to their specialty.

- **Flops**, a rabbit. Shy and low-key, collects books. A quiet counterpoint to the louder cast, likely found in cozy, hidden spots.
- **Greta**, a badger. Construction vibes, likes digging, self-appointed "public works" keeping the pipes from leaking. Natural gatekeeper and guide for tunnel content.
- **Cameo**, a fox. Talented artist with sweet fashion sense and dramatic flair, likes to perform. Fits observation moments (watching a show) and the shop, swag and fashion system.
- **Salazar**, a snake. Snarky, can't be bothered, basks in the sun, sneaks into places to get things. The access and heist specialist, who justifies reaching tight or off-limits spots.

### Casting and inclusivity

The goal is a cast that reads as unremarkably, naturally varied in race, age and gender. It neither bends stereotypes as a statement nor defaults into ones that would kill the vibe. Gendered characters such as the dinner party ladies and the lawnmower guy are fine; what matters is variety across the cast.

- **Named humans** are the place to be visibly, deliberately varied. Each is a real character, so it never reads as a checklist.
- **Ambient archetypes** rotate appearance across repeated spawns, so none becomes demographically monolithic.
- **Animal cast diversity**, including gender and queerness, is expressed through art and personality. It is part of who characters *are*, never a plot thread.

## 5. Relationships, vibe and gossip

### Individual relationships: attention, not points

- There is no visible point-scoring. Relationship health follows interaction time and the game clock, tuned per character. Cass wants frequent interaction; Hugo prefers to be left alone.
- Attention is the scarce resource, so investing in one relationship means less for others. This works as a soft **mode-switcher** for variation, not a min-maxing grind.
- Some relationships start tense: Ralph is a rival, and there's friction with the crows. Everything can be rebalanced. Even total enemies can become friends within about an hour of play.
- **No guilt.** Relationships can drift or sour as flavor only: Hugo grumbles, Ralph sulks. Nobody stays upset long, and sometimes a character checks in to see if Charlie wants to fix things.

### Relationships between other characters

Each pair of characters has its own default relationship and an adjustable scalar that gates tiers of dialogue and behavior, from collaborative to competitive. Charlie influences these indirectly through shared experiences:

- Charlie and Tabs help Steve, so Steve and Tabs become pals.
- Charlie and Tabs gang up on Ralph, so Ralph turns competitive toward both.

The player observes and lightly influences this web. It is not a UI to optimize.

### Vibe meter

A neighborhood-wide "how's the block feeling about Charlie" meter sits above the individual relationships. It responds to the *pattern* of play over time (does Charlie check in on everyone, or fixate on one friend group?) and rewards showing up with intention.

- **It is invisible.** There is no on-screen meter. The player feels it in the world.
- It gently reskins the game. Different ambient encounters and mini-games surface at different vibe states, without gating content or failing the player.
- The middle is the resting state. Bad vibes don't last, and recovery is always available.
- Charlie only gets in real trouble if he *causes* it, and even then the result is temporary, colorful and comedic, not a punishment.
- The recovery curve and rate stay open until there's something playable to test.

### Gossip: the narrative bus

Gossip is mostly flavor, but it's what makes the game's invisible scalars (vibe and relationships) feel real. The chef grumbles about "that cat" before the player has even met him; characters reference yesterday's antics. It carries:

- trouble and slapstick moments
- mini-game results, so a 5-star skate run becomes a story and not just a personal score
- item finds and drops, even when nothing mechanical is at stake
- relationship shifts

The crows are the specialists, and can be bribed with shiny things, which loops gossip back into items and relationships.

## 6. Interaction and trouble

### Verb + noun + reaction

Most interaction is "walk up and tap," built on a grid. A limited set of objects (trash cans, crates, fences, telephone wires, tunnels) and actions (knock over, balance, scare, spy, crawl) recombine into far more possibilities than their raw count suggests.

| Category | Examples | Feel |
|---|---|---|
| **Physical play** | Crates, fences, rooftops | Pure movement and traversal joy |
| **Mischief** | Trash cans, scaring birds | Small chaos with a reaction or payoff |
| **Observation** | Spying on neighbors, watching skaters | Passive, soaks in neighborhood life |
| **Micro-hunts** | Mice in tunnels, fleeing rats | Light risk and chase |

**Chain reactions across categories are the real payoff.** Knocking over a can makes the lawnmower guy look over. Any interaction can draw a nearby character's reaction, which feeds gossip.

Some interactions, such as the pipe/tunnel crawl, break out into a distinct mini-game. That's a texture break, not the norm.

### Trouble and slapstick

Short bursts of action, variable in length, always at least a little funny.

- **Baseline slapstick** is constant, low-effort texture: trash cans going over, dogs barking and bonking into things.
- **Jackpot moments** are rare, bigger payoffs worth sharing: "Hugo ended up on the roof"; "the dinner party lady fell in the pool."

Jackpots emerge from the simulation and aren't scripted, but the same trigger conditions reliably produce the same class of outcome. Dedicated players can learn and repeat "recipes," a combinatorial analog to the GTA "car on the skyscraper" community phenomenon. A jackpot should be legible in hindsight even when it wasn't planned.

Failure is never heavily penalized. It's "try again," or in higher-stakes cases "try again once conditions reset," such as when the angry chef goes back inside.

## 7. Buddies, invitations and items

### Buddy system

Charlie can pair with another character for higher-value activities such as mischief and fetch quests.

- **NPC-initiated:** a character approaches mid-activity with an offer ("Tabs asks if Charlie wants to raid the dumpster").
- **Player-initiated:** the player seeks out a character and sees a suggested activity.

Both use one lightweight template: **[character] + [activity] + [yes/no or 2–3 choice]**. Never a menu tree or dialogue system.

- **Declining is always free.** It's "maybe tomorrow!", not a relationship hit. Invitations carry no scarcity or struggle.
- **Social consequences are shown at the invite.** If going with Tabs means standing up Cass, that's flagged up front, and the player can often route around it, for example by bringing Cass along.

### Items

Charlie has no inventory. He's a cat with a mouth, and he carries exactly **one item at a time**. This forces a small decision at every find (carry this, or drop it for something better) and removes the need for inventory UI. Quest tools are carried in his mouth like any other item. Swag is decoration, not a carried item.

Items such as a tuna can, a lost engagement ring, a smelly tennis ball or boxer shorts off a clothesline typically have 3–5 possible outcomes. A found ring can go to the lady who lost it, go to the crows, or be abandoned.

| Tier | Commitment | If it goes nowhere |
|---|---|---|
| **Ambient finds** | None | No penalty; still generates flavor and gossip |
| **Accepted fetch quests** | A promise to a character | Small, temporary vibe penalty with that character |

Saying yes carries real, if minor, weight. Ambient play never does.

## 8. Mini-games

Breakaway moments with a special camera angle, contained action and shared scoring. This is the one place the game may ask for more skill, timing and intentionality. Failure stays low-stakes.

**Skill types:** action, agility/climbing, puzzle, loot/grab, sneak, social. They're spread deliberately so no player profile is locked out of top scores.

**Relational framing** is a second axis on top of skill type:

- **Solo:** Charlie against the environment (tunnel crawl, fire escape climb).
- **Competitive:** Charlie against a character (checkers with Cass, a skateboard contest with Tabs). Flavor stakes only. Win or lose there's no relationship impact, just banter and gossip.
- **Collaborative:** Charlie and a character toward a shared goal (finding a lost bone with Hugo).

**Shared 5-star scale,** consistent everywhere so players always know how they're judged:

| Stars | Meaning |
|---|---|
| **5** | Big win |
| **4** | Great job |
| **3–4** | The common, expected outcome; the game is generally generous |
| **2** | "Better luck next time"; requires not paying attention |
| **1** | Comedic failure; requires actively biffing it or tapping the wrong thing |

Failure is effectively opt-in, which keeps the floor soft and still gives skilled play a real ceiling to chase. Mini-games exit through a short [panel cutscene](#panel-cutscenes).

## 9. Cred and the shop

**Cred** is the sole currency. It's earned primarily by winning mini-games and passively by keeping the vibe meter high, so players who skip mini-games still have a path to swag. Cred simply accumulates; no sink or decay math is planned yet.

It's spent at a local shop on **swag**, which is purely flavor and decoration. Wearing swag earns ambient compliments, even from unnamed humans ("even the noname humans remark on that cool cat").

The shop also sells **quest tools** that unlock specific interactions, such as a bone to distract Hugo while Charlie raids the dumpster at Giovanni's. Charlie carries these in his mouth, under the [one-item rule](#items).

## 10. Time, session and progression

### Day and night

One hour of day, one hour of night, internal to the game and not synced to local time. A short (~10 minute), purely visual sunset/sunrise transition bridges them.

Both modes use the same interaction systems:

- **Cast changes.** Some characters are day-only, some night-only, some around the clock. Theophilus and Gino anchor the night. Fewer humans are out.
- **Parameters shift.** Making a racket is no big deal by day but can wake an angry neighbor at night. Same mechanics, a different consequence, still temporary and comedic.

### Session

- **Pick up and wander.** No checklist and no session goals. A player might sit on a fence and watch the world, wait for someone to show up, or go looking for something to do. Goals are emergent and opt-in.
- **Paused when closed (v1).** No offline simulation or "while you were away" recap. This is a deliberate scope cut, chosen so live-clock mechanics can be layered in later without restructuring the game.

### Progression

No unlock ladder. The full neighborhood, cast and systems are available from the start. Depth comes from combinatorial richness and environmental entropy, not gated content. New areas and characters may arrive as expansions, which is a release strategy and not an in-game mechanic.

### Onboarding

No tutorial island and no fixed start. Charlie begins each new game at one of a few randomized locations. The UI teaches itself through use: tap to interact, invite prompts, the 5-star language.

## 11. Visual direction

### Style target

A cozy early-to-mid 90s cartoon neighborhood in modern 3D, with a VHS/cable-TV-era UI and a subtle CRT/tape feel. Style references: *Hey Arnold*, *Recess*, *Berenstain Bears*, *Looney Tunes*, *Danger Mouse*.

**Not** synthwave. **Not** kitsch. No neon, no heavy glitch, no fake tape damage.

### Era dials

Closer to the 80s reads softer, cozier and more straightforward. Closer to Y2K reads punchier and more "extreme." Charlie Cat sits in the early-mid 90s.

- **Saturation:** slightly above muted. Soft, but clearer than the 80s. Nothing electric.
- **Pose and features:** broad expressions and squash-and-stretch are welcome. No "extreme" angles or aggressive poses.
- **Line and shape:** soft, rounded outlines and simple shapes. No sharp, aggressive angles.

### World

- **Painted-backdrop feel.** Flat-colored characters against textured, gouache-style environments that are softer and more muted than the cast.
- **Warm, slightly dusty palette.** Late-afternoon light, brick, faded paint. No pure saturated primaries outside characters.
- **Lived-in detail.** Cluttered stoops, wires, fire escapes, chain link, hand-painted signage. Detail is texture, not rendering complexity.
- **Graphic silhouettes.** Bold shapes over fine detail.

### Characters

Simplified anatomy, exaggerated expressions and a punchy palette per character, so the cast reads instantly at small mobile sizes. Characters and animation run a bit more expressive than the environment, which stays calm enough to idle in.

### Partial references

From memory, not verified. No known game combines this exact look.

- ***Alien: Isolation*, *Signalis*:** restrained CRT and period effects on a 3D render and UI, though the tone is dark.
- ***Cuphead*:** old-cartoon feel through grain, texture and color treatment, not gimmicks.
- ***Jet Set Radio*:** cel-shaded 3D with era-specific graphic UI.
- ***TMNT: Shredder's Revenge*:** a good model for environments, though the franchise tone is grungier and more sci-fi.

## 12. Rendering

### Engine

The game is built in Godot and exported natively to mobile. The verb/noun/reaction grid, relationships and gossip live as plain data and logic, separate from the scenes, so they can be tested without rendering anything.

### Base approach

- Cel-shaded characters with a 2–3 step toon ramp.
- Inverted-hull outlines in a darker shade of each object's own color, not pure black.
- Environments textured like painted backdrops, with visible brush texture and baked-in soft lighting.
- Light film grain and soft bloom on the world.

### VHS/CRT post-process

| Effect | Treatment |
|---|---|
| **Soft focus** | Slight horizontal blur or low-pass, so edges feel broadcast, not pixel-sharp. Does most of the work |
| **Color bleed** | Reds and warm tones smear a few pixels right. Faint |
| **Phosphor glow** | Gentle bloom on highlights |
| **Scanlines** | Very low opacity, fading toward screen edges |
| **Vignette and corner softness** | Slight darkening and blur at edges. No barrel curvature on the playfield, which hurts legibility on small screens |
| **Tonal lift** | Raised blacks and slightly compressed highlights, like a tape transfer |
| **Temporal softness** | A touch of frame blending or ghosting on fast motion |

**Intensity rules**

- Cap intensity so characters always read at small sizes.
- Go lighter during normal play, stronger in menus, scoring screens and transitions.
- Provide a "reduced effects" toggle for lower-end phones, since the stack costs a few fullscreen passes.

## 13. UI

VHS/cable-TV flavor lives in the UI chrome while the world stays clean.

- Tape-label typography.
- On-screen-display text for state changes, e.g. "PLAY ▶".
- 5-star scores on a rental-tape-style sticker.
- Broadcast-schedule language for the sunset/sunrise transition.

**Restraint rule:** one retro device per surface.

## 14. Action, sound and cutscenes

### Action effects

Slapstick violence is abstracted the cartoon way, using animated *things* (clouds, stars, smears). Comic-book conventions (onomatopoeia lettering, halftone, panel borders) are out, so the game doesn't read as a comic-book fan game.

- **Tussle cloud:** a dust cloud with paws, tails and the occasional head poking out. It runs for a beat, then flings both animals into a wall with stars circling their heads.
- **Impact:** a brief held frame, squash-and-stretch on landing, then a lump or dizzy stars.
- **Motion:** air streamers behind a skateboard, foot-dust poofs on takeoff, smears or multiple-image frames on very fast moves.
- **Humans:** a jittery symbol bubble (#$!&@*) over the door when someone comes out shouting. Keeps it PG.
- **Anticipation:** a visible wind-up before big moments.

Effects are **2D sprites in the 3D scene**, animated on twos or threes at a lower frame rate than the 3D motion, for a hand-drawn-over-cel feel.

### Sound

Sound carries the comic-book energy: slide whistles, boings, wood-block bonks, cymbal crashes. Audio only, with no on-screen text for sound effects.

### Panel cutscenes

Short diptych or triptych sequences that close out mini-games and double as a load screen while Charlie is relocated.

- Two or three panels slide or wipe in to show the outcome. The star rating picks the version: big win, so-so, or comic face-plant.
- Gossip can appear as a panel, such as a crow or neighbor reacting.
- The last panel sets up where Charlie ends up (strolling off, napping on a stoop), then the game cuts to him there.
- Framed like a split-screen broadcast, not a comic page: no gutters, speech balloons or lettering. Same VHS treatment as the rest.
- Limited animation inside panels: slow pans, parallax, held poses, effects on twos.
- About 1–3 seconds and skippable, so it never gates a low-friction loop.
- Combinations vary by game, rating and character.

**No custom art.** Panels are captured from the live 3D scene with extra pizzazz:

- angles birds-eye never uses (low hero, tight push-in, dutch tilt)
- a wider lens and exaggerated perspective
- heavier outlines and a stronger color grade
- rim light or a flat colored backdrop
- scaled-up effect sprites
- a limited frame rate

**Staging** uses canned poses and short animations per outcome, possibly mixed with ring-buffer replay of recent transforms, which would show what actually just happened. Canned poses give more control over the comedy.

### Reusable kit of parts

Each piece is separate so it can be reused. Gameplay action cameras draw on the same shot library as cutscenes.

| Part | Responsibility |
|---|---|
| **Capture** | Secondary cameras rendering to low-res targets. Knows nothing about what's being shown |
| **Shot library** | Reusable angles applicable to any subject |
| **Pose library** | Canned poses and short animations per outcome, plus replay clips if the ring buffer is built |
| **Panel layout** | Diptych/triptych arrangements, wipe-ins, VHS treatment |
| **Effect sprites** | Stars, dust clouds, air streamers, symbol bubble. Shared with gameplay |
| **Sequencer** | Picks shots, poses and layout from the event and rating, and handles the relocation. The only piece that knows about game events |

## 15. Business model

Early thinking, not finalized. Exact pricing is pending market analysis.

- **No** subscription, ads or microtransactions.
- **Free demo:** a small slice of the world and a couple of characters.
- **Full game:** one-time purchase, $3.99.
- **Expansions:** $2.99 each.

The value proposition is emotional attachment to the cast and setting. Retention comes from the variety, depth and replayability of the world, not from monetization pressure or engagement hooks.

## 16. Decisions

Settled by Reif on 2026-12-24. These override the source documents where they differ.

- **Crows:** no penalty for startling them. This replaces the vibe/gossip dip in the Character Roster.
- **Giovanni's:** on Main Street, not 39th Ave.
- **Casting:** gendered NPCs are fine. The goal is variety.
- **Vibe meter:** invisible, felt in the world. This drops the corner channel bug from the UI language.
- **Purchases:** quest tools are carried in Charlie's mouth. Swag is just flavor and decoration.
- **Era:** early-to-mid 90s. This replaces "Brooklyn in 1989" and the 80s/90s bold-outline style in the Design Concept.
- **Engine:** Godot. This replaces "Three.js or similar" in Aesthetics & Rendering.

## 17. Open questions

### Cast and world

- [ ] Remaining roster: individual rats and mice, the named humans (only Giovanni has a name so far), and default relationships between pairs. The core animal cast is otherwise covered in section 4.
- [ ] Esther's group dynamics with the cats.
- [ ] Crossing points and their placement across the map.

### Systems

- [ ] Simulation states needed for legible but emergent jackpots: chase, fear, object positions, buddy presence.
- [ ] Full mini-game roster against the skill-type × relational-framing matrix.
- [ ] Shop specifics: swag catalog, cred pricing, which items double as quest tools.
- [ ] Vibe recovery curve and rate, to be tuned in play.
- [ ] How players learn crossing points, chain reactions and mini-game controls without explicit teaching.
- [ ] Any offline routines or decay after v1. For v1 this is answered: the world pauses.

### Visuals and sound

- [ ] Exact palette: punchy per-character colors against the muted environment range.
- [ ] Outline weight and color rules.
- [ ] Post-process intensity per context (play, menu, transition) and performance budget on target phones.
- [ ] UI typeface and the full set of on-screen-display elements.
- [ ] Whether the day/night transition gets a visual treatment beyond lighting.
- [ ] Panel cutscenes: canned poses, ring-buffer replay, or a mix.
- [ ] Effect sprite list and frame-rate rules (twos or threes).
- [ ] Sound effect palette and how it maps to the effects.

### Business

- [ ] Final pricing, pending market analysis.

## 18. Next step: the slice

A small Godot test: one alley, Charlie, a trash can and the full VHS/CRT effects, running on a real mid-range phone. It should show whether the look reads at phone size and whether the effects run well enough.
