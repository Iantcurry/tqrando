import 'package:tqrando/services/card.dart';
import 'package:yaml/yaml.dart';

TQCard buildCard (YamlMap n){
  final empty = [];
  TQCard c = TQCard(name: n['Name']);

  for (var combo in n['Combo'] ?? empty) {
    c.combo.add(combo);
  }
  for (var combo in n['Meta'] ?? empty) {
    c.meta.add(combo);
  }

  for (var keyword in n['Keywords'] ?? empty) {
    c.keywords.add(keyword);
  }

  c.memo = n['Memo'] ?? '';

  return c;
}

class Quest {

  late String name;
  late String number = '-';
  late String wildernessmonster = 'Giant Rat';
  late List<TQCard> heroes = [];
  late List<TQCard> marketplace = [];
  late List<TQMonster> monsters = [];
  late List<TQRoom> rooms = [];
  late List<TQCard> guardians =[];



  Quest (YamlMap node) {

    final empty = [];
    name = node['Quest'];
    if(node['Number'] != null) number = node['Number'].toString();
    if(node['WildernessMonster'] != null) wildernessmonster = node['WildernessMonster'];

    for (var h in node['Heroes'] ?? empty)
    {
      TQCard newcard = buildCard(h);     
      heroes.add(newcard);
    }
    for (var m in node['Marketplace'] ?? empty)
    {
      TQCard newcard = buildCard(m);
      marketplace.add(newcard);
    }
    
    for (var mo in node['Monsters'] ?? empty)
    {
      TQMonster newcard = TQMonster(buildCard(mo));
      newcard.level = mo['Level'] ?? 0;
      monsters.add(newcard);
    }
    for (var g in node['Guardians'] ?? empty)
    {
      TQCard newcard = buildCard(g);
      guardians.add(newcard);
    }
    for (var r in node['Dungeon Rooms'] ?? empty)
    {
      TQRoom newcard = TQRoom(buildCard(r));
      newcard.level = r['Level'] ?? 0;
      rooms.add(newcard);
    }

  }
  




}

String intToRoman(int value) {
  final numerals = <int, String>{
    1000: 'M',
    900: 'CM',
    500: 'D',
    400: 'CD',
    100: 'C',
    90: 'XC',
    50: 'L',
    40: 'XL',
    10: 'X',
    9: 'IX',
    5: 'V',
    4: 'IV',
    1: 'I',
  };

  var result = '';
  for (final entry in numerals.entries) {
    while (value >= entry.key) {
      result += entry.value;
      value -= entry.key;
    }
  }
  return result;
}