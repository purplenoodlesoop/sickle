import "package:caffeine/caffeine.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:sickle_core/src/state/state.dart";
import "package:sickle_core/src/tab/item.dart";
import "package:sickle_core/src/tab/split.dart";
import "package:sickle_core/src/tab/tab.dart";

final stateLoaded = Event<State>();

final stateSynced = Event<State>();

final tabOpened = Event<({Tab tab, String space, bool select})>();
final tabSelected = Event<({String id, DateTime at})>();
final tabClosed = Event<({String id, DateTime at, ISet<String> live})>();
final tabRemoved = Event<String>();
final pinToggled = Event<String>();
final favoriteToggled = Event<({String id, String into})>();
final tabNavigated = Event<({String id, String url, String title})>();
final tabTitled = Event<({String id, String title})>();
final tabScrolled = Event<({String id, double y})>();
final tabRenamed = Event<({String id, String? name})>();
final emojiSet = Event<({String id, String? emoji})>();
final iconFound = Event<({String id, String? url})>();
final tabPinned = Event<String>();
final tabUnpinned = Event<String>();
final tabFavorited = Event<String>();
final favoriteReordered = Event<({String id, int to})>();
final tabUnfavorited = Event<({String id, String into})>();
final homeReset = Event<String>();
final homeSet = Event<String>();
final tabMoved = Event<({String id, String space, Placement to})>();
final tabMovedToToday = Event<({String id, String space, int index})>();
final tabMovedToSpace = Event<({String id, String space})>();

final folderCreated = Event<({Folder folder, String space, Placement at})>();
final folderRenamed = Event<({String id, String name})>();
final folderToggled = Event<String>();
final folderDeleted = Event<({String id, DateTime at})>();
final folderMoved = Event<({String id, String space, Placement to})>();

final splitCreated = Event<({String first, String second, String id})>();
final addedToSplit = Event<({String tab, String split})>();
final panePopped = Event<String>();
final paneFocused = Event<({String pane, DateTime at})>();
final splitLaidOut = Event<({String split, SplitLayout layout})>();
final splitResized = Event<({String split, IList<double> fractions})>();
final folderSplit = Event<String>();
final splitFolded = Event<String>();
