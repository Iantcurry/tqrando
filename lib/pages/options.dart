import 'dart:math';
import 'package:flutter/material.dart';
import 'package:tqrando/services/quest.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Options extends StatefulWidget {
  const Options({super.key});

  @override
  State<Options> createState() => _OptionsState();
}

class _OptionsState extends State<Options> {
  late List<Quest> quests;
  late List<String> questnames;
  late List<bool> questselected;
  late List<String> wildernessmonster;
  late List<String> wildernessTiles = ['Wilderness', 'Home Port', 'Random'];
  late List<String> cardblacklist = [];
  String? _selectedMonster;
  String? _selectedWildernessTile;
  bool _initialized = false;
  double _wmsliderValue = 50.0;
  double _wtsliderValue = 50.0;

  Future<void> saveSettings() async {
    List<String> selectedQuests = [];
    for (int i = 0; i < questnames.length; i++) {
      if (questselected[i]) {
        selectedQuests.add(questnames[i]);
      }
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('blacklist', cardblacklist);
    await prefs.setString('wildernessmonster', _selectedMonster ?? 'Giant Rat');
    await prefs.setString('wildernesstile', _selectedWildernessTile ?? 'Wilderness');
    await prefs.setStringList('selectedquests', selectedQuests);
    await prefs.setDouble('wmslider', _wmsliderValue);
    await prefs.setDouble('wtslider', _wtsliderValue);
    await prefs.reload();
  }

  void loadPreferences() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      cardblacklist = prefs.getStringList('blacklist') ?? [];
      _selectedMonster = prefs.getString('wildernessmonster') ?? 'Giant Rat';
      _selectedWildernessTile = prefs.getString('wildernesstile') ?? 'Wilderness';
      List<String> selectedQuests = prefs.getStringList('selectedquests') ?? [];
      questselected = questnames.map((name) => selectedQuests.contains(name)).toList();
      _wmsliderValue = prefs.getDouble('wmslider') ?? 50.0;
      _wtsliderValue = prefs.getDouble('wtslider') ?? 50.0;
    });
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {


      quests =
          ModalRoute.of(context)!.settings.arguments as List<Quest>;
      questnames = quests.map((q) => q.name).toList();
      questselected = List.filled(questnames.length, true);
      wildernessmonster = quests
          .map((q) => q.wildernessmonster)
          .toSet()
          .toList();
      wildernessmonster.add('Random');

      loadPreferences();

      _initialized = true;
    }
  }

  @override
  void dispose() {
    saveSettings().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        await saveSettings();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text('Options'),
          foregroundColor: Colors.white,
          backgroundColor: Colors.black,
        ),
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(50.0),
              child: ListView(
                children: [
                  ExpansionTile(
                    title: Text('Available Quests'),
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

                    children: questnames.asMap().entries.map((entry) {
                      final index = entry.key;
                      final name = entry.value;
                      return CheckboxListTile(
                        onChanged: (bool? b) {
                          if (b == null) return;
                          setState(() {
                            questselected[index] = b;
                            saveSettings();
                          });
                        },
                        value: questselected[index],
                        title: Text(
                          name,
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 1.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: DropdownMenu<String>(
                                textStyle: TextStyle(color: Colors.white),
                                menuStyle: MenuStyle(
                                  backgroundColor:
                                      WidgetStatePropertyAll<Color>(
                                        Colors.black,
                                      ),
                                  shape:
                                      WidgetStatePropertyAll<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10.0,
                                          ),
                                          side: BorderSide(
                                            color: Colors.white,
                                            width: 1.0,
                                          ),
                                        ),
                                      ),
                                ),
                                initialSelection: _selectedMonster,
                                selectOnly: true,
                                label: Text(
                                  'Wilderness Monster',
                                  style: TextStyle(color: Colors.white),
                                ),
                                dropdownMenuEntries: wildernessmonster
                                    .map(
                                      (monster) => DropdownMenuEntry(
                                        value: monster,
                                        label: monster,
                                        labelWidget: Text(
                                          monster,
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onSelected: (String? value) {
                                  setState(() {
                                    _selectedMonster = value;
                                    saveSettings();
                                  });
                                },
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                if (wildernessmonster.isEmpty) return;
                                setState(() {
                                  _selectedMonster =
                                      wildernessmonster[Random().nextInt(
                                        wildernessmonster.length,
                                      )];
                                  saveSettings();
                                });
                              },
                              child: Image.asset('assets/dice-cube.png'),
                            ),
                          ],
                        ),
                        Visibility(
                          visible: _selectedMonster == 'Random',
                          child: Column(
                            children: [
                              Text(
                                'Giant Rat Chance: ${_wmsliderValue.toStringAsFixed(0)}%',
                                style: TextStyle(color: Colors.white),
                              ),
                              Slider(
                                onChanged: (double value) {
                                    setState(() => _wmsliderValue = value);
                                    saveSettings();
                                    },
                                value: _wmsliderValue,
                                min: 0,
                                max: 100,
                                label: '${_wmsliderValue.toStringAsFixed(0)}%',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 1.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: DropdownMenu<String>(
                                textStyle: TextStyle(color: Colors.white),
                                menuStyle: MenuStyle(
                                  backgroundColor:
                                      WidgetStatePropertyAll<Color>(
                                        Colors.black,
                                      ),
                                  shape:
                                      WidgetStatePropertyAll<
                                        RoundedRectangleBorder
                                      >(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10.0,
                                          ),
                                          side: BorderSide(
                                            color: Colors.white,
                                            width: 1.0,
                                          ),
                                        ),
                                      ),
                                ),
                                initialSelection: _selectedWildernessTile,
                                selectOnly: true,
                                label: Text(
                                  'Wilderness Tile',
                                  style: TextStyle(color: Colors.white),
                                ),
                                dropdownMenuEntries: wildernessTiles
                                    .map(
                                      (tile) => DropdownMenuEntry(
                                        value: tile,
                                        label: tile,
                                        labelWidget: Text(
                                          tile,
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onSelected: (String? value) {
                                  setState(() {
                                    _selectedWildernessTile = value;
                                    saveSettings();
                                  });
                                },
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                if (wildernessTiles.isEmpty) return;
                                setState(() {
                                  _selectedWildernessTile =
                                      wildernessTiles[Random().nextInt(
                                        wildernessTiles.length,
                                      )];
                                  saveSettings();
                                });
                              },
                              child: Image.asset('assets/dice-cube.png'),
                            ),
                          ],
                        ),
                        Visibility(
                          visible: _selectedWildernessTile == 'Random',
                          child: Column(
                            children: [
                              Text(
                                'Wilderness Chance: ${_wtsliderValue.toStringAsFixed(0)}%',
                                style: TextStyle(color: Colors.white),
                              ),
                              Slider(
                                onChanged: (double value) {
                                    setState(() => _wtsliderValue = value);
                                    saveSettings();
                                    },
                                value: _wtsliderValue,
                                min: 0,
                                max: 100,
                                label: '${_wtsliderValue.toStringAsFixed(0)}%',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: Colors.black, thickness: 0.0),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 1.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    padding: EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card Blacklist',
                          style: TextStyle(color: Colors.white),
                          textAlign: TextAlign.left,
                        ),
                        ListView(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            for (var card in cardblacklist)
                              ListTile(
                                title: Text(
                                  card,
                                  style: TextStyle(color: Colors.white),
                                ),
                                trailing: IconButton(
                                  icon: Icon(Icons.delete, color: Colors.white),
                                  onPressed: () {
                                    setState(() {
                                      cardblacklist.remove(card);
                                      saveSettings();
                                    });
                                  },
                                ),
                              ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              side: BorderSide(color: Colors.white, width: 1.0),
                            ),
                            child: Text(
                              'Add Card to Blacklist',
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                '/choosecard',
                                arguments: quests,
                              );
                              setState(() {
                                if (result != null) {
                                  cardblacklist.add(result.toString());
                                  saveSettings();
                                }
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
