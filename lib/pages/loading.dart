import 'package:flutter/material.dart';
import 'package:yaml/yaml.dart';
import 'package:flutter/services.dart' as s;
import 'package:tqrando/services/quest.dart';

class Loading extends StatefulWidget {
  const Loading({super.key});

  @override
  State<Loading> createState() => _LoadingState();
}

class _LoadingState extends State<Loading> {

  void initSetup() async {

    var data = await s.rootBundle.loadString('assets/cards.yaml');
    var cardyaml = loadYaml(data);
    List<Quest> quests = [];

    for (var questNode in cardyaml)
    {
      quests.add(Quest(questNode));
    }

    //await Future.delayed(const Duration(seconds: 1));

    Navigator.pushReplacementNamed(context, '/mainview', arguments: quests);
  }

  @override
  void initState() {
    super.initState();

    initSetup();

  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[900],
      body: Padding(
        padding: EdgeInsets.all(50.0),
        child: Center(
          child: Text ('loading page'),
        ),
      ),
    );
  }
}