/** The tabs of an invented person, and the Spaces they stand in. */
export type Tab = {
  readonly id: string;
  readonly title: string;
  /** Whose page it is, as the address shows it. */
  readonly site: string;
  readonly hue: number;
  /** The Space in which it opens. */
  readonly space: SpaceId;
  readonly says: readonly string[];
  readonly sign?: "playing" | "dev";
};

export type SpaceId = "sickle" | "home" | "work" | "evenings";

export type Folder = { readonly name: string; readonly tabs: readonly string[] };

export type Space = {
  readonly id: SpaceId;
  readonly name: string;
  readonly hue: number;
  readonly icon: "arcs" | "leaf" | "tools" | "moon";
  /** A theme is light or dark by itself, whatever the system is. */
  readonly isDark: boolean;
  /** Where the sun stands on its way over the page, or the moon in a dark Space: 0 is where it rises. */
  readonly light: number;
  readonly folders: readonly Folder[];
  readonly pinned: readonly string[];
  readonly today: readonly string[];
};

export const spaces: readonly Space[] = [
  {
    id: "sickle",
    name: "Sickle",
    hue: 292,
    icon: "arcs",
    isDark: false,
    light: 0.8,
    folders: [],
    pinned: [],
    today: ["chairs", "shop", "rain", "lisbon"],
  },
  {
    id: "home",
    name: "At home",
    hue: 152,
    icon: "leaf",
    isDark: false,
    light: 0.42,
    folders: [{ name: "Kitchen", tabs: ["pancakes", "fennel"] }],
    pinned: ["bus"],
    today: ["fern", "green"],
  },
  {
    id: "work",
    name: "Work",
    hue: 48,
    icon: "tools",
    isDark: false,
    light: 0.16,
    folders: [{ name: "Autumn fair", tabs: ["stalls", "posters"] }],
    pinned: ["calendar"],
    today: ["projector", "synonym"],
  },
  {
    id: "evenings",
    name: "Evenings",
    hue: 266,
    icon: "moon",
    isDark: true,
    light: 0.3,
    folders: [{ name: "Films to see", tabs: ["keeper", "trains"] }],
    pinned: ["piano"],
    today: ["stars"],
  },
];

export const tabs: readonly Tab[] = [
  {
    id: "moon",
    title: "Why the moon looks like a sickle",
    site: "almanac.example",
    hue: 85,
    space: "sickle",
    says: [
      "Half of the moon is always lit, the half that faces the sun. What changes is how much of that half faces us.",
      "A few days after new moon, the sun shines on it almost from behind. We see only a thin edge of the lit side, bent around the ball: a sickle.",
      "North of the equator, the edge is on the right while the moon grows, and on the left while it shrinks. South of it, it’s the other way around.",
    ],
  },
  {
    id: "soup",
    title: "Lentil soup for a cold evening",
    site: "recipes.example",
    hue: 40,
    space: "home",
    says: [
      "Soften an onion and two carrots in oil. Add a cup of red lentils, a spoonful of cumin, and four cups of water.",
      "Twenty minutes later it’s soup. Lemon at the end, not before.",
    ],
  },
  {
    id: "chairs",
    title: "Forty chairs, compared",
    site: "chairs.example",
    hue: 350,
    space: "sickle",
    says: ["Number thirty-one is the comfortable one. It always is."],
  },
  {
    id: "shop",
    title: "shop :5173",
    site: "localhost:5173",
    hue: 150,
    space: "sickle",
    sign: "dev",
    says: [
      "A page you’re building. It’s named after its project and its port, so you can find it again.",
    ],
  },
  {
    id: "rain",
    title: "Rain on a tin roof",
    site: "sounds.example",
    hue: 235,
    space: "sickle",
    sign: "playing",
    says: [
      "You can pause whatever’s playing from the sidebar, no matter which Space you’re in. A tab that’s playing is never put to sleep.",
    ],
  },
  {
    id: "lisbon",
    title: "Trains to Lisbon",
    site: "trains.example",
    hue: 200,
    space: "sickle",
    says: ["Three connections. The middle one goes along the sea."],
  },
  {
    id: "pancakes",
    title: "Pancakes, five ways",
    site: "recipes.example",
    hue: 40,
    space: "home",
    says: ["The first one never works. That’s true of all five."],
  },
  {
    id: "fennel",
    title: "What goes with fennel",
    site: "recipes.example",
    hue: 40,
    space: "home",
    says: ["Orange, mostly."],
  },
  {
    id: "bus",
    title: "Bus times",
    site: "bus.example",
    hue: 25,
    space: "home",
    says: ["The 12 comes every ten minutes. You’ve just missed it."],
  },
  {
    id: "fern",
    title: "how often to water a fern",
    site: "plants.example",
    hue: 140,
    space: "home",
    says: ["When the soil feels dry, and not because it’s Sunday."],
  },
  {
    id: "green",
    title: "Forty shades of green",
    site: "paint.example",
    hue: 160,
    space: "home",
    says: ["It will be the second one."],
  },
  {
    id: "stalls",
    title: "Stalls and tents",
    site: "fair.example",
    hue: 60,
    space: "work",
    says: ["Twenty-two stalls, and one tent that nobody can fold."],
  },
  {
    id: "posters",
    title: "Posters, second draft",
    site: "fair.example",
    hue: 60,
    space: "work",
    says: ["The pumpkin is bigger now."],
  },
  {
    id: "calendar",
    title: "Team calendar",
    site: "calendar.example",
    hue: 250,
    space: "work",
    says: ["Nothing on Friday afternoon. Keep it that way."],
  },
  {
    id: "projector",
    title: "projector shows only blue",
    site: "help.example",
    hue: 220,
    space: "work",
    says: ["It’s the cable."],
  },
  {
    id: "synonym",
    title: "another word for “nice”",
    site: "words.example",
    hue: 100,
    space: "work",
    says: ["Pleasant. Kind. Or say what was nice about it."],
  },
  {
    id: "keeper",
    title: "The Keeper’s Dog",
    site: "films.example",
    hue: 15,
    space: "evenings",
    says: ["A lighthouse, a storm, and a dog that knows more than it says."],
  },
  {
    id: "trains",
    title: "Nine Night Trains",
    site: "films.example",
    hue: 15,
    space: "evenings",
    says: ["Nine short films, each as long as a ride."],
  },
  {
    id: "piano",
    title: "Piano for the left hand",
    site: "scores.example",
    hue: 300,
    space: "evenings",
    says: ["Page two is easier than it looks. Page three isn’t."],
  },
  {
    id: "stars",
    title: "What’s up there tonight",
    site: "almanac.example",
    hue: 85,
    space: "evenings",
    says: ["If it’s clear, look south around ten."],
  },
];

export const tabOf = (id: string): Tab => {
  const found = tabs.find((tab) => tab.id === id);
  if (found === undefined) {
    throw new Error(`there is no tab ${id}`);
  }
  return found;
};
