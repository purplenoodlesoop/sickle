import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// How short of memory the computer says it is.
enum Shortage { none, warned, critical }

/// What the platform knows of memory: how short it is, which pages take more
/// than is sensible, which far more, and whether nobody was there for long.
typedef Strain = ({
  Shortage shortage,
  ISet<String> heavy,
  ISet<String> huge,
  bool away,
});

const Strain noStrain = (
  shortage: Shortage.none,
  heavy: ISetConst({}),
  huge: ISetConst({}),
  away: false,
);
