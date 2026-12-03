const List<String> kPartnerNotesZh = [
  '今天路过一棵开花的树，想到你。',
  '加班到现在，窗外的灯一盏盏灭。',
  '这边下雨了，伞忘在公司。',
  '吃到一家很像你口味的面馆。',
  '有点困，但还是想把今天说给你听。',
  '刚刚抬头，看到很好看的云。',
  '地铁上单曲循环一首老歌。',
  '今天有点累，不过还好。',
  '是那种想和你一起散步的天气。',
  '买了你上次说的那个牌子的酸奶。',
  '早上差点睡过头，跑着去赶车。',
  '晚安，明天也要好好吃饭。',
];

const List<String> kPartnerNotesEn = [
  'Passed a tree in bloom today and thought of you.',
  'Still at work; the windows are going dark one by one.',
  'It is raining here and my umbrella is at the office.',
  'Found a noodle place that tastes like yours.',
  'Sleepy, but I still wanted to tell you about today.',
  'Looked up just now — the clouds were lovely.',
  'One old song on repeat the whole way home.',
  'A tiring day, but I am okay.',
  'The kind of weather that makes me want to walk with you.',
  'Bought that yogurt brand you mentioned.',
  'Almost overslept and ran for the train.',
  'Good night — remember to eat tomorrow.',
];

const List<String> kPartnerNotesRu = [
  'Сегодня прошёл мимо цветущего дерева и вспомнил тебя.',
  'Ещё на работе, окна гаснут одно за другим.',
  'Здесь дождь, а зонт остался в офисе.',
  'Нашёл лапшичную, где вкус как у тебя.',
  'Устал, но всё равно хотел рассказать тебе о дне.',
  'Только что поднял голову — облака красивые.',
  'Старая песня на повторе всю дорогу домой.',
  'День был тяжёлый, но я в порядке.',
  'Такая погода, что хочется гулять с тобой.',
  'Купил тот йогурт, о котором ты говорила.',
  'Чуть не проспал и бежал на поезд.',
  'Спокойной ночи, не забудь поесть завтра.',
];

String partnerNoteText(int index, String lang) {
  final list = lang == 'ru'
      ? kPartnerNotesRu
      : lang == 'en'
          ? kPartnerNotesEn
          : kPartnerNotesZh;
  return list[index % list.length];
}
