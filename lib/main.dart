import 'package:flutter/material.dart';
import 'package:tqrando/pages/loading.dart';
import 'package:tqrando/pages/mainview.dart';
import 'package:tqrando/pages/options.dart';
import 'package:tqrando/pages/choosecard.dart';

void main() {

  runApp (MaterialApp(

    initialRoute: '/',

    routes: {
      '/':(context) => Loading(),
      '/mainview':(context) => Mainview(),
      '/options':(context) => Options(),
      '/choosecard':(context) => ChooseCard(),

    }

  ));


}
