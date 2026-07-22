import 'package:tqrando/services/quest.dart';
import 'package:tqrando/services/card.dart';

class RandomCompilation {
  List<TQCard> heroes = [];
  List<TQCard> marketplace = [];
  TQCard guardians = TQCard(name: 'No Guardian');
  List<TQMonster> monsters = [];
  List<TQRoom> rooms = [];

  RandomCompilation();
}

bool hasEnoughCards(
  List<Quest> quests,
  List<String> blacklist,
) {
  final availableHeroes = <TQCard>[];
  final availableMarketplace = <TQCard>[];
  final availableGuardians = <TQCard>[];
  final availableMonsters = <TQMonster>[];
  final availableRooms = <TQRoom>[];

  for (final quest in quests) {
    for (final hero in quest.heroes) {
      if (!blacklist.contains(hero.name)) {
        availableHeroes.add(hero);
      }
    }
    for (final card in quest.marketplace) {
      if (!blacklist.contains(card.name)) {
        availableMarketplace.add(card);
      }
    }
    for (final guardian in quest.guardians) {
      if (!blacklist.contains(guardian.name)) {
        availableGuardians.add(guardian);
      }
    }
    for (final monster in quest.monsters) {
      if (!blacklist.contains(monster.name)) {
        availableMonsters.add(monster);
      }
    }
    for (final room in quest.rooms) {
      if (!blacklist.contains(room.name)) {
        availableRooms.add(room);
      }
    }
  }

  if (availableHeroes.length < 4) {
    return false;
  }
  if (availableMarketplace.length < 8) {
    return false;
  }
  if (availableGuardians.isEmpty) {
    return false;
  }
  if (availableMonsters.length < 3) {
    return false;
  }
  if (availableRooms.length < 6) {
    return false;
  }

  return true;
}

void collectCardMetadata(
  Iterable<TQCard> cards,
  List<String> keywords,
) {
  for (final card in cards) {
    keywords.addAll(card.keywords);
    keywords.addAll(card.meta);
  }
}

void collectCardCombodata(
  Iterable<TQCard> cards,
  List<String> combo,
) {
  for (final card in cards) {
    combo.addAll(card.combo);
  }

  final uniqueCombo = combo.toSet().toList();
  combo
    ..clear()
    ..addAll(uniqueCombo);
}

void removeGoodCards(List<TQCard> cardstoremove, List<String> combo)
{
  List<TQCard> newlist = [];
  newlist.addAll(cardstoremove);

  for (TQCard c in cardstoremove)
  {
    bool removecard = false;
    for (String s in c.keywords)
    {
      if (combo.contains(s)) {
        combo.remove(s);
        removecard = true;
      }
    }
    if (removecard) newlist.remove(c);
  }

  cardstoremove.clear();
  cardstoremove.addAll(newlist);
}

bool hasKeywords(List<String> combos, List<String> keywords)
{
  final counts1 = <String, int>{};
  for (final value in combos) {
    counts1[value] = (counts1[value] ?? 0) + 1;
  }

  final counts2 = <String, int>{};
  for (final value in keywords) {
    counts2[value] = (counts2[value] ?? 0) + 1;
  }

  for (final entry in counts1.entries) {
    if ((counts2[entry.key] ?? 0) < entry.value) {
      return false;
    }
  }

  return true;
}

List<TQCard> createCardList(List<Quest> quests, RandomCompilation rc, String keyword)
{
  List<TQCard> cardswithkeyword = [];

  for (Quest q in quests){
    for (TQCard m in q.marketplace){
      if (m.keywords.contains(keyword)) if (!rc.marketplace.contains(m)) cardswithkeyword.add(m);
      if (m.meta.contains(keyword))  if (!rc.marketplace.contains(m)) cardswithkeyword.add(m);
    }
    for (TQCard mo in q.monsters){
      if (mo.keywords.contains(keyword))  if (!rc.monsters.contains(mo)) cardswithkeyword.add(mo);
      if (mo.meta.contains(keyword))  if (!rc.monsters.contains(mo)) cardswithkeyword.add(mo);
    }
  }

  return cardswithkeyword;
}

int getMonsterLevel(List<Quest> quests, String name)
{
  for (Quest q in quests)
  {
    for (TQMonster m in q.monsters)
    {
      if (m.name == name) return m.level ?? 0;
    }
  }

  return 0;
}

bool checkComboLogic(List<Quest> quests, 
                     RandomCompilation rc, 
                     List<TQCard> cardstoremove, 
                     List<String> combos){

  List<String> keywords = [];

  collectCardMetadata(rc.heroes, keywords);
  collectCardMetadata(rc.marketplace, keywords);
  collectCardMetadata(rc.monsters, keywords);
  keywords.addAll(rc.guardians.keywords);
  keywords.addAll(rc.guardians.meta);

  if(hasKeywords(combos, keywords) || combos.isEmpty || cardstoremove.isEmpty) {
    print('Combo empty: ${combos.isEmpty}');
    print('cardstoremove empty: ${cardstoremove.isEmpty}');
    print('Logic good: ${hasKeywords(combos,keywords)}');
    return true;
  }

  //Pick a combo to hunt
  combos.shuffle();
  String chosencombo = combos.first;

  //find all the cards with that keyword from the available quests (market/monster only)
  List<TQCard> cardswithkeyword = createCardList(quests, rc, chosencombo);

  //  If unable to find a card with that combo, remove combo from list, and pass to recursion
  if (cardswithkeyword.isEmpty)
  {
    print('=> first no card check - $chosencombo');
    combos.removeWhere((e) => e == chosencombo);
  }
  else
  {
    bool cardpicked = false;
    TQCard newcard = TQCard(name: 'empty');
    TQCard oldcard = TQCard(name: 'empty');
    String type = 'Monster';

    while (!cardpicked) {
      if (cardswithkeyword.isEmpty) {
        combos.remove(chosencombo);
        print('$chosencombo - No Card');
        return checkComboLogic(quests, rc, cardstoremove, combos);
      }

      //Pick a card from that list
      cardswithkeyword.shuffle();
      newcard = cardswithkeyword.first;
      List<TQCard> cardstopick = [];
      type = 'Monster';

      for (final keyword in ['Weapon', 'Spell', 'Item', 'Ally']) {
        if (newcard.keywords.contains(keyword)) {
          type = keyword;
          break;
        }
      }
      print(chosencombo);
      print(type);
      print(newcard.name);
      //Swap that card with one in the cardstoremove if possible
      if (type == 'Weapon')
      {
        cardstopick = cardstoremove.where((e) => e.keywords.contains('Weapon')).toList();
      }
      if (type == 'Item')
      {
        cardstopick = cardstoremove.where((e) => e.keywords.contains('Item')).toList();
      }
      if (type == 'Spell')
      {
        cardstopick = cardstoremove.where((e) => e.keywords.contains('Spell')).toList();
      }
      if (type == 'Ally')
      {
        cardstopick = cardstoremove.where((e) => e.keywords.contains('Ally')).toList();
      }
      if (type == 'Monster')
      {
        for (TQCard c in cardstoremove)
        {
          if (getMonsterLevel(quests, c.name) == getMonsterLevel(quests, newcard.name)) cardstopick.add(c);
        }
      }
      print(cardstopick.map((e) => e.name).toList());
      if (cardstopick.isEmpty) {
        cardswithkeyword.removeAt(0);
        continue;
      }
      cardpicked = true;
      cardstopick.shuffle();
      oldcard = cardstopick.first;
    }
    //Swap that card with the same name from rc
    for (int i = 0; i < rc.marketplace.length; i++)
    {
      if (rc.marketplace[i].name == oldcard.name) {
        rc.marketplace[i] = newcard;
      }
    }
    for (int i = 0; i < rc.monsters.length; i++){
      if (rc.monsters[i].name == oldcard.name){
        TQMonster monster = TQMonster(newcard);
        monster.level = getMonsterLevel(quests, monster.name);
        rc.monsters[i] = monster;
      }
    }
    //remove card from cards to remove and combo from combos
    combos.remove(chosencombo);
    cardstoremove.remove(oldcard);
  }
  //recall checkComboLogic
  return checkComboLogic(quests, rc, cardstoremove, combos);
}

bool checkLogic(List<Quest> quests, RandomCompilation tocheck, int globalcount)
{
  List<String> combo = [];
  List<TQCard> cardstoremove = [];

  collectCardCombodata(tocheck.heroes, combo);

  final expandedCombo = <String>[];
  for (final item in combo) {
    expandedCombo.add(item);
    expandedCombo.add(item);
    expandedCombo.add(item);
  }
  combo
    ..clear()
    ..addAll(expandedCombo);

  cardstoremove.addAll(tocheck.marketplace);
  cardstoremove.addAll(tocheck.monsters);

  removeGoodCards(cardstoremove, combo);

  return checkComboLogic(quests, tocheck, cardstoremove, combo);

}

RandomCompilation randomizeAll(
  List<Quest> quests, [
  List<String> blacklist = const [],
  void Function(String message)? onMessage,
]) {
  if (!hasEnoughCards(quests, blacklist)) {
    throw StateError('Not enough cards available in the selected quests to build a full randomization.');
  }

  RandomCompilation rc = RandomCompilation();
  bool logicgood = false;
  int counter = 0;

  while (rc.heroes.length < 4) {
    rc.heroes = randomizeHeroes(quests, blacklist);
  }

  while (!logicgood && counter < 20000)
  {
    rc.marketplace = randomizeMarketplace(quests, blacklist);
    rc.guardians = randomizeGuardians(quests, blacklist);
    rc.monsters = randomizeMonsters(quests, blacklist);
    rc.rooms = randomizeRooms(quests, blacklist);
    logicgood = checkLogic(quests, rc, counter);
    counter++;
  }

  onMessage?.call('RandomizeAll completed with counter: $counter');
  return rc;
}

List<TQCard> randomizeHeroes(
  List<Quest> quests, [
  List<String> blacklist = const [],
]) {
  List<TQCard> heroes = [];
  List<TQCard> picks = [];
  for (Quest q in quests) {
    for (TQCard h in q.heroes) {
      if (!blacklist.contains(h.name)) {
        heroes.add(h);
      }
    }
  }

  List<TQCard> fighterheroes = heroes
      .where((element) => element.keywords.contains('Fighter'))
      .toList();
  if (fighterheroes.isNotEmpty) {
    fighterheroes.shuffle();
    picks.add(fighterheroes.first);
  }
  List<TQCard> wizardheroes = heroes
      .where(
        (element) =>
            element.keywords.contains('Wizard') &&
            element.name != fighterheroes.first.name,
      )
      .toList();
  if (wizardheroes.isNotEmpty) {
    wizardheroes.shuffle();
    picks.add(wizardheroes.first);
  }
  List<TQCard> rogueheroes = heroes
      .where(
        (element) =>
            element.keywords.contains('Rogue') &&
            element.name != fighterheroes.first.name &&
            element.name != wizardheroes.first.name,
      )
      .toList();
  if (rogueheroes.isNotEmpty) {
    rogueheroes.shuffle();
    picks.add(rogueheroes.first);
  }
  List<TQCard> clericheroes = heroes
      .where(
        (element) =>
            element.keywords.contains('Cleric') &&
            element.name != fighterheroes.first.name &&
            element.name != wizardheroes.first.name &&
            element.name != rogueheroes.first.name,
      )
      .toList();
  if (clericheroes.isNotEmpty) {
    clericheroes.shuffle();
    picks.add(clericheroes.first);
  }

  return picks;
}

List<TQCard> randomizeMarketplace(
  List<Quest> quests, [
  List<String> blacklist = const [],
]) {

  List<TQCard> marketplace = [];
  
  List<TQCard> weapons = [];
  for (Quest q in quests) {
    for (TQCard w in q.marketplace) {
      if (!blacklist.contains(w.name) && w.keywords.contains('Weapon')){
        weapons.add(w);
      }
    }
  }
  weapons.shuffle();
  marketplace.addAll(weapons.take(2));

  List<TQCard> items = [];
  for (Quest q in quests) {
    for (TQCard i in q.marketplace) {
      if (!blacklist.contains(i.name) && i.keywords.contains('Item')) items.add(i);
    }
  }
  items.shuffle();
  marketplace.addAll(items.take(2));

  List<TQCard> spells = [];
  for (Quest q in quests) {
    for (TQCard s in q.marketplace) {
      if (!blacklist.contains(s.name) && s.keywords.contains('Spell')) spells.add(s);
    }
  }
  spells.shuffle();
  marketplace.addAll(spells.take(2));

  List<TQCard> extras = [];
  for (Quest q in quests) {
    for (TQCard a in q.marketplace) {
      if (!blacklist.contains(a.name)) extras.add(a);
    }
  }

  bool extrasgood = false;
  while (!extrasgood) {
    extras.shuffle();
    extrasgood = true;
    for (TQCard e in extras.take(2)) {
      if (marketplace.any((element) => element.name == e.name)){
        extrasgood = false;
      }
    }
  }
  marketplace.addAll(extras.take(2));

  return marketplace;
}

TQCard randomizeGuardians(
  List<Quest> quests, [
  List<String> blacklist = const [],
]) {
  List<TQCard> guardians = [];
  for (Quest q in quests) {
    for (TQCard g in q.guardians) {
      if (!blacklist.contains(g.name)) {
        guardians.add(g);
      }
    }
  }
  guardians.shuffle();
  return guardians.isNotEmpty ? guardians.first : TQCard(name: 'No Guardian');
}

List<TQMonster> randomizeMonsters(
  List<Quest> quests, [
  List<String> blacklist = const [],
]) {
  List<TQMonster> level1monsters = [];
  List<TQMonster> level2monsters = [];
  List<TQMonster> level3monsters = [];
  for (Quest q in quests) {
    for (TQMonster m in q.monsters) {
      if (!blacklist.contains(m.name)) {
        switch (m.level) {
          case 1:
            level1monsters.add(m);
            break;
          case 2:
            level2monsters.add(m);
            break;
          case 3:
            level3monsters.add(m);
            break;
        }
      }
    }
  }
  level1monsters.shuffle();
  level2monsters.shuffle();
  level3monsters.shuffle();
  return [
    ...level1monsters.take(1),
    ...level2monsters.take(1),
    ...level3monsters.take(1),
  ];
}

List<TQRoom> randomizeRooms(
  List<Quest> quests, [
  List<String> blacklist = const [],
]) {
  List<TQRoom> level1rooms = [];
  List<TQRoom> level2rooms = [];
  List<TQRoom> level3rooms = [];
  for (Quest q in quests) {
    for (TQRoom r in q.rooms) {
      if (!blacklist.contains(r.name)) {
        switch (r.level) {
          case 1:
            level1rooms.add(r);
            break;
          case 2:
            level2rooms.add(r);
            break;
          case 3:
            level3rooms.add(r);
            break;
        }
      }
    }
  }
  level1rooms.shuffle();
  level2rooms.shuffle();
  level3rooms.shuffle();
  return [
    ...level1rooms.take(2),
    ...level2rooms.take(2),
    ...level3rooms.take(2),
  ];
}
