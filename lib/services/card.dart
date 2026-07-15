class TQCard {

  String name;
  List<String> keywords = [];
  List<String> meta = [];
  List<String> combo = [];
  String memo = '';


  TQCard ({required this.name, List<String>? keywords, List<String>? meta, List<String>? combo, this.memo = "", }):
        keywords = keywords ?? [],
        meta = meta ?? [],
        combo = combo ?? []; 

  

}

class TQRoom extends TQCard {

  int? level;

  TQRoom (TQCard c) : super(name: c.name)
  {
    name = c.name;
    keywords = c.keywords;
    meta = c.meta;
    combo = c.combo;
    memo = c.memo;
  }

}

class TQMonster extends TQCard {
  int? level;

  TQMonster (TQCard c) : super(name: c.name)
  {
    name = c.name;
    keywords = c.keywords;
    meta = c.meta;
    combo = c.combo;
    memo = c.memo;
  }
  
}