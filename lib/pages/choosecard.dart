import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:tqrando/services/quest.dart';
import 'package:tqrando/services/card.dart';

class ChooseCard extends StatefulWidget {
  const ChooseCard({super.key});

  @override
  State<ChooseCard> createState() => _ChooseCardState();
}

class _ChooseCardState extends State<ChooseCard> {

  late List<Quest> quests;
  late List<String> names = [];
  String? result;

  double _dropdownWidth(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white) ??
        const TextStyle(color: Colors.white);
    final painter = TextPainter(textDirection: TextDirection.ltr);
    var widest = 0.0;

    for (final name in names) {
      painter.text = TextSpan(text: name, style: baseStyle);
      painter.layout();
      widest = math.max(widest, painter.size.width);
    }

    final maxWidth = MediaQuery.of(context).size.width - 32;
    return math.min(widest + 48, maxWidth);
  }

  @override
  Widget build(BuildContext context) {

    quests = ModalRoute.of(context)!.settings.arguments as List<Quest>;
 
    return Scaffold(
      
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Choose Card'),
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Text('Choose Card Type', style: TextStyle(color: Colors.white)),
          DropdownMenu(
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
            initialSelection: 'Choose Type',
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'Hero', label: 'Hero', 
                                labelWidget: Text('Hero', style: TextStyle(color: Colors.white))),
              DropdownMenuEntry(value: 'Marketplace', label: 'Marketplace', 
                                labelWidget: Text('Marketplace', style: TextStyle(color: Colors.white))),
              DropdownMenuEntry(value: 'Monster', label: 'Monster', 
                                labelWidget: Text('Monster', style: TextStyle(color: Colors.white))),
              DropdownMenuEntry(value: 'Room', label: 'Room', 
                                labelWidget: Text('Room', style: TextStyle(color: Colors.white))),
              DropdownMenuEntry(value: 'Guardian', label: 'Guardian', 
                                labelWidget: Text('Guardian', style: TextStyle(color: Colors.white))),
            ],
            onSelected: (String? newValue) {
              names.clear();
              switch (newValue) {
                case 'Hero':
                  for (Quest q in quests){
                    for (TQCard h in q.heroes){
                      names.add(h.name);
                    }
                  }
                  break;
                case 'Marketplace':
                  for (Quest q in quests){
                    for (TQCard m in q.marketplace){
                      names.add(m.name);
                    }
                  }
                  break;
                case 'Monster':
                  for (Quest q in quests){
                    for (TQMonster mo in q.monsters){
                      names.add(mo.name);
                    }
                  }
                  break;
                case 'Room':
                  for (Quest q in quests){
                    for (TQRoom r in q.rooms){
                      names.add(r.name);
                    }
                  }
                  break;
                case 'Guardian':
                  for (Quest q in quests){
                    for (TQCard g in q.guardians){
                      names.add(g.name);
                    }
                  }
                  break;

              }
              names.sort();
              setState(() {
                names = names;
              });
            },
          ),
          Divider(),
          DropdownMenu(
            width: _dropdownWidth(context),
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
            initialSelection: names.isNotEmpty ? names.first : null,
            dropdownMenuEntries: names.map((name) => DropdownMenuEntry(value: name, label: name, labelWidget: Text(name, style: TextStyle(color: Colors.white)))).toList(),
            onSelected: (String? newValue) {
              result = newValue;
            },
          ),
          Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, result);
                },
                child: Text('OK'),
              ),
              SizedBox(width: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, null);
                },
                child: Text('Cancel'),
              ),
            ],
          ),
        ]
      ),
    );
  }
}

void setPreferences(){
  
}