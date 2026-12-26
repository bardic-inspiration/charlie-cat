// The media are local so the gallery also works when opened from disk.
const roster = [
  ['Cass', 'Tortoiseshell cat', 'The fence-top chatterbox wants everyone in on the joke, especially her.', 'A paw goes up, then she throws her head back in a laugh.'],
  ['Tabs', 'Tabby cat', 'A skater and sketchbook regular who knows every shortcut in the neighborhood.', 'He nods to the beat, misses a count and leans into his headphones.'],
  ['Hugo', 'Bulldog', 'A big bark and a soft heart. Almost nothing gets him up from a nap.', 'He snores, catches a scent and opens one eye.'],
  ['Esther', 'Dog', 'She wants a place in the cats’ crew. A tennis ball can derail her whole afternoon.', 'She tracks the bounce and springs after it.'],
  ['Gino', 'Cat', 'The night crew’s karaoke star makes everything look easy, even on four wheels.', 'He rolls up, dips his shades and gives a slow wink.'],
  ['Hector', 'Doberman–shepherd', 'A neighborhood coach who likes a little applause for keeping everyone safe.', 'He scans the block, perks an ear and puffs out his chest.'],
  ['Ralph', 'Raccoon', 'This backyard inventor has a plan for every trash can on the block.', 'He sizes up a wrench, then brandishes it in triumph.'],
  ['Steve', 'Crow', 'The sisters’ goofy little brother would do anything to impress them.', 'He hops and flaps to show off a shiny find.'],
  ['Lina', 'Crow', 'One third of the neighborhood gossip exchange. She gets the first word.', 'She leans close and whispers a secret.'],
  ['Meena', 'Crow', 'A collector of secrets with an eye for the value of a trade.', 'She turns her head to appraise a gleaming trinket.'],
  ['Tina', 'Crow', 'The sister who can barely wait to pass the story on.', 'She does a double take, then fans her wings.'],
  ['Theophilus', 'Owl', 'A watchful night owl with a treehouse full of vinyl.', 'He turns toward a sound and keeps time with a record under his wing.'],
  ['Flops', 'Rabbit', 'A shy book collector who knows the quietest corners of the block.', 'He peeks out over his book, then ducks behind it.'],
  ['Greta', 'Badger', 'The self-appointed public works department keeps the tunnels running.', 'She plants her shovel and gives a firm nod.'],
  ['Cameo', 'Fox', 'An artist with a gift for fashion and a weakness for an audience.', 'She sweeps her tail out and takes a theatrical bow.'],
  ['Salazar', 'Snake', 'A sunbather with a sharp tongue and a knack for getting into tight spots.', 'He coils back, gives a sideways look and flicks his tongue.'],
].map(([name, species, bio, action]) => {
  const id = name.toLowerCase();
  const base = '../../studies/cast/' + id;
  return { id, name, species, bio, action, video: base + '.mp4', poster: base + '.jpg' };
});
if (typeof module !== "undefined") module.exports = roster;
else window.CHARLIE_CAST = roster;
