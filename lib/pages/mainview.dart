import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tqrando/services/quest.dart';
import 'package:tqrando/services/randomizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Mainview extends StatefulWidget {
  const Mainview({super.key});

  @override
  State<Mainview> createState() => _MainviewState();
}

class _MainviewState extends State<Mainview> {
  late SharedPreferences prefs;
  String? wildernessmonster;
  String? wildernesstile;
  double wmsliderValue = 50.0;
  double wtsliderValue = 50.0;
  List<Quest> availableQuests = [];
  List<Quest> quests = [];
  List<String> blacklist = [];
  bool _initialized = false;
  bool _prefsLoaded = false;
  String chosenwm = 'Giant Rat';
  String chosenwt = 'Wilderness';
  List<String> heroTitles = [];
  List<String> heroRoleLabels = ['Fighter', 'Wizard', 'Rogue', 'Cleric'];
  RandomCompilation rc = RandomCompilation();
  int guardianlevel = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      quests = ModalRoute.of(context)!.settings.arguments as List<Quest>;
      _initialized = true;
      _loadPrefs();
    }
  }

  @override
  void initState() {
    super.initState();
  }

  void randomizerSetup() {
    //try {
      rc = randomizeAll(
        availableQuests,
        blacklist,
        (message) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
                margin: EdgeInsets.only(
                  bottom: MediaQuery.of(context).size.height * 0.12,
                  left: 16,
                  right: 16,
                ),
              ),
            );
          }
        },
      );
    /*} catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
        Future.delayed(const Duration(milliseconds: 500), () async {
          if (mounted) {
            await Navigator.pushNamed(context, '/options', arguments: quests);
            if (mounted) {
              await _loadPrefs();
            }
          }
        });
      }
      return;
    }*/
    rc.marketplace.sort((a, b) => a.name.compareTo(b.name));

    heroTitles = List<String>.generate(rc.heroes.length, (index) {
      final hero = rc.heroes[index];
      final roleLabel = index < heroRoleLabels.length
          ? heroRoleLabels[index]
          : 'Hero';
      return '${hero.name} - $roleLabel\n${hero.keywords}\n${hero.combo}';
    });
    heroTitles.sort();

    if (wildernessmonster == 'Random') {
      if (Random().nextInt(100) + 1 < wmsliderValue) {
        chosenwm = 'Giant Rat';
      } else {
        List<String> wm = availableQuests
            .where((e) => e.wildernessmonster != 'Giant Rat')
            .map((e) => e.wildernessmonster)
            .whereType<String>()
            .toList();
        wm.shuffle();
        if (wm.isNotEmpty) {
          chosenwm = wm.first;
        } else {
          chosenwm = 'Giant Rat (defaulted)';
        }
      }
    } else {
      chosenwm = wildernessmonster as String;
    }
    if (wildernesstile == 'Random') {
      if (Random().nextInt(100) + 1 < wmsliderValue) {
        chosenwt = 'Wilderness';
      } else {
        // This needs to eventually be actually added to Yaml and properly pulled, but for now this works.
        /*List<String> wm = availableQuests
            .where((e) => e.wildernessmonster != 'Wilderness')
            .map((e) => e.wildernessmonster)
            .whereType<String>()
            .toList();*/
        List<String> wt = ['Home Port'];
        wt.shuffle();
        if (wt.isNotEmpty) {
          chosenwt = wt.first;
        } else {
          chosenwt = 'Wilderness (defaulted)';
        }
      }
    } else {
      chosenwt = wildernesstile as String;
    }

    guardianlevel = Random().nextInt(4) + 4;
  }

  Future<void> _loadPrefs() async {
    prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    List<String> selectedQuests = prefs.getStringList('selectedquests') ?? [];

    wmsliderValue = prefs.getDouble('wmslider') ?? 50.0;
    wtsliderValue = prefs.getDouble('wtslider') ?? 50.0;
    wildernessmonster = prefs.getString('wildernessmonster');
    wildernesstile = prefs.getString('wildernesstile');
    blacklist = prefs.getStringList('blacklist') ?? [];
    availableQuests = quests
        .where((quest) => selectedQuests.contains(quest.name))
        .toList();
    randomizerSetup();
    _prefsLoaded = true;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_prefsLoaded) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Thunderstone Quest Randomizer'),
          foregroundColor: Colors.white,
          backgroundColor: Colors.black,
          toolbarHeight: 50.0,
        ),
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Thunderstone Quest Randomizer'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.black,
        toolbarHeight: 50.0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () async {
              await Navigator.pushNamed(context, '/options', arguments: quests);
              if (mounted) {
                await Future.delayed(const Duration(milliseconds: 200));
                await _loadPrefs();
              }
            },
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(50.0, 10.0, 50.0, 00.0),
              child: ListView(
                children: <Widget>[
                  ExpansionTile(
                    title: Text('Heroes', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: heroTitles
                        .map(
                          (heroTitle) => Card(
                            child: ListTile(
                              title: Text(heroTitle),
                              tileColor: Colors.black,
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 1.0,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Weapons', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: rc.marketplace
                        .where((element) => element.keywords.contains('Weapon'))
                        .map(
                          (element) => Card(
                            child: ListTile(
                              title: Text('${element.name}\n${element.keywords}\n${element.combo}'),
                              tileColor: Colors.black,
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 1.0,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Items', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: rc.marketplace
                        .where((element) => element.keywords.contains('Item'))
                        .map(
                          (element) => Card(
                            child: ListTile(
                              title: Text('${element.name}\n${element.keywords}\n${element.combo}'),
                              tileColor: Colors.black,
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 1.0,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Spells', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: rc.marketplace
                        .where((element) => element.keywords.contains('Spell'))
                        .map(
                          (element) => Card(
                            child: ListTile(
                              title: Text('${element.name}\n${element.keywords}\n${element.combo}'),
                              tileColor: Colors.black,
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 1.0,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Allies', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: rc.marketplace
                        .where((element) => element.keywords.contains('Ally'))
                        .map(
                          (element) => Card(
                            child: ListTile(
                              title: Text('${element.name}\n${element.keywords}\n${element.combo}'),
                              tileColor: Colors.black,
                              textColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(
                                  color: Colors.white,
                                  width: 1.0,
                                ),
                              ),
                              onTap: () {},
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Monsters', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children:
                        rc.monsters
                            .map(
                              (element) => Card(
                                child: ListTile(
                                  title: Text(
                                    '${element.name} - Level ${intToRoman(element.level as int)}\n${element.keywords}',
                                  ),
                                  tileColor: Colors.black,
                                  textColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    side: BorderSide(
                                      color: Colors.white,
                                      width: 1.0,
                                    ),
                                  ),
                                  onTap: () {},
                                ),
                              ),
                            )
                            .toList()
                          ..insert(
                            0,
                            Card(
                              child: ListTile(
                                title: Text('$chosenwm - Level 0'),
                                tileColor: Colors.black,
                                textColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  side: BorderSide(
                                    color: Colors.white,
                                    width: 1.0,
                                  ),
                                ),
                                onTap: () {},
                              ),
                            ),
                          ),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Guardians', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children: [
                      Card(
                        child: ListTile(
                          title: Text('${rc.guardians.name} - Level ${intToRoman(guardianlevel)}'),
                          tileColor: Colors.black,
                          textColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                            side: BorderSide(color: Colors.white, width: 1.0),
                          ),
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  ExpansionTile(
                    title: Text('Rooms', textAlign: TextAlign.center),
                    textColor: Colors.white,
                    collapsedTextColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: Colors.white, width: 1.0),
                    ),
                    children:
                        rc.rooms
                            .map(
                              (element) => Card(
                                child: ListTile(
                                  title: Text(
                                    '${element.name} - Level ${intToRoman(element.level as int)}',
                                  ),
                                  tileColor: Colors.black,
                                  textColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    side: BorderSide(
                                      color: Colors.white,
                                      width: 1.0,
                                    ),
                                  ),
                                  onTap: () {},
                                ),
                              ),
                            )
                            .toList()
                          ..insert(
                            0,
                            Card(
                              child: ListTile(
                                title: Text('$chosenwt - Level 0'),
                                tileColor: Colors.black,
                                textColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  side: BorderSide(
                                    color: Colors.white,
                                    width: 1.0,
                                  ),
                                ),
                                onTap: () {},
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          FloatingActionButton(
            onPressed: () {
              setState(() {randomizerSetup();});
            },
            child: const Image(
              image: AssetImage('assets/dice-cube.png'),
              width: 50,
              height: 50,
            ),
          ),
        ],
      ),
    );
  }
}
