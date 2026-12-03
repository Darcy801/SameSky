import '../models/sky_entry.dart';

/// 中、英、俄三语文案。语言切换直接换一个 AppText 实例，页面不需要重建模型。
/// 俄语是一带一路沿线的常用语种，用来满足课程的大作业要求。
class AppText {
  const AppText(this.lang);

  /// 'zh' / 'en' / 'ru'
  final String lang;

  /// 日期、城市名这类格式化文本沿用英文写法。
  bool get english => lang != 'zh';

  String _pick(String zh, String en) {
    if (lang == 'ru') return _ru[en] ?? en;
    return lang == 'en' ? en : zh;
  }

  String get appName => 'SameSky';
  String get appNameZh => '同一天空';
  String get appSubtitle =>
      _pick('两个人的心情气象台', 'a weather station for two');

  String get tabSky => _pick('天空', 'Sky');
  String get tabRecord => _pick('记录', 'Record');
  String get tabMemory => _pick('回忆', 'Memories');

  String get ourSky => _pick('我们的天空', 'Our Sky');
  String get me => _pick('我', 'Me');
  String get partner => _pick('TA', 'Them');

  String togetherDay(int days) {
    if (lang == 'ru') return 'День $days под одним небом';
    return _pick('一起记录的第 $days 天', 'Day $days under one sky');
  }
  String get notPaired =>
      _pick('还没有配对，去配对吧', 'Not paired yet — pair now');
  String get waitingPair => _pick('等待配对', 'Waiting');

  String recordedToday(int count) {
    if (lang == 'ru') return 'Сегодня $count/1';
    return _pick('今日记录 $count/1', 'Today $count/1');
  }
  String get worldMood => _pick('世界心情', 'World mood');

  String mood(Mood mood) {
    switch (mood) {
      case Mood.sunny:
        return _pick('晴', 'Sunny');
      case Mood.cloudy:
        return _pick('阴', 'Cloudy');
      case Mood.rainy:
        return _pick('雨', 'Rainy');
      case Mood.thunder:
        return _pick('雷', 'Storm');
      case Mood.snowy:
        return _pick('雪', 'Snowy');
    }
  }

  String temp(double? value) {
    if (value == null) return '--';
    return '${value.round()}°';
  }

  String skyCaption(Mood? mood, {required bool mine}) {
    if (mood == null) {
      return mine
          ? _pick('我这边还没有天气', 'No weather here yet')
          : _pick('TA 那边的天空还没连上', 'Their sky is not connected yet');
    }
    if (mine) {
      switch (mood) {
        case Mood.sunny:
          return _pick('我这边出太阳了', 'The sun is out here');
        case Mood.cloudy:
          return _pick('我这边云有点厚', 'Clouds are gathering here');
        case Mood.rainy:
          return _pick('我这边下雨了', 'It is raining here');
        case Mood.thunder:
          return _pick('我这边在打雷', 'Thunder over here');
        case Mood.snowy:
          return _pick('我这边下雪了', 'It is snowing here');
      }
    }
    switch (mood) {
      case Mood.sunny:
        return _pick('你那边出太阳了', 'The sun is out on your side');
      case Mood.cloudy:
        return _pick('你那边云有点厚', 'Clouds are gathering there');
      case Mood.rainy:
        return _pick('你那边下雨了', 'It is raining on your side');
      case Mood.thunder:
        return _pick('你那边在打雷', 'Thunder over there');
      case Mood.snowy:
        return _pick('你那边下雪了', 'It is snowing there');
    }
  }

  String get homeFooter => _pick(
        '两座城市，两个时区，同一片天空',
        'Two cities, two time zones, one sky',
      );
  String get partialCache =>
      _pick('部分天空来自上次缓存', 'Part of the sky is from cache');
  String get tapToPair => _pick('点击去配对', 'Tap to pair');
  String get noPartner => _pick('TA 的天空还空着', 'Their sky is still empty');
  String get moments => _pick('分钟前更新', 'min ago');
  String get justNow => _pick('刚刚更新', 'Just updated');
  String get settingsAbout => _pick(
        '移动应用软件开发 · 第 10 / 11 课',
        'Mobile App Development · Lesson 10 / 11',
      );

  // 记录页
  String get recordTitle => _pick('记录今天', 'Record today');
  String get recordMood => _pick('今天想说什么', "Today's mood");
  String get recordHint =>
      _pick('写一点今天的事，或此刻的心情…', 'A line about today, or how you feel…');
  String get recordCity => _pick('城市', 'City');
  String get recordLocalTime => _pick('当地时间', 'Local time');
  String get recordTip => _pick(
        '提交后写入本地，再模拟同步给对方',
        'Saved locally, then synced to them (simulated)',
      );
  String get submit => _pick('放进天空', 'Send to the sky');
  String get update => _pick('更新今天的天空', 'Update today');
  String get alreadyRecorded =>
      _pick('今天已经记过了，可以再改一次', 'Already recorded today — edit it');
  String get needMood => _pick('先选一个今天的心情', 'Pick a mood first');
  String get needNote =>
      _pick('写一句话再放进天空', 'Write a line before sending');
  String get savedToSky => _pick('已放进天空，也同步给 TA 了', 'Saved and synced');
  String get noteLength => _pick('80 字以内', 'Up to 80 characters');

  // 世界页
  String get worldTitle => _pick('世界今天的心情', "Today's world mood");
  String get worldIntro => _pick(
        '用四座城市的真实天气，给同一天画一张心情切面',
        'Four cities, one shared day, seen as a mood cross-section',
      );
  String get loadingSky => _pick('正在拉取天空…', 'Fetching the sky…');
  String get loadFailed => _pick('天空没连上', 'Sky not reachable');
  String get retry => _pick('重试', 'Retry');
  String get fromCache => _pick('上次保存的天空', 'Last saved sky');
  String get updatedAt => _pick('更新于', 'Updated');
  String get pullToRefresh =>
      _pick('下拉刷新，重新接一次天空', 'Pull down to reconnect');
  String get worldOff =>
      _pick('世界心情已关闭，可以在设置里重新打开', 'World mood is off — enable it in settings');
  String get worldNote => _pick(
        '世界心情用当地天气做比喻，不是真实用户数据。',
        'World mood borrows local weather as a metaphor, not real user data.',
      );
  String get clear => _pick('晴', 'Clear');
  String get overcast => _pick('阴', 'Overcast');
  String get rainGroup => _pick('雨', 'Rain');

  // 回忆页
  String get memoryTitle => _pick('回忆日历', 'Memory calendar');
  String get memoryHint =>
      _pick('点某天，看两个人那天各自的心情', 'Tap a day to see both sides');
  String get memoryLegend => _pick('同一天能记两条，才算一起', 'Two notes on one day');
  String get today => _pick('今天', 'Today');
  String get noEntry => _pick('这一天还没有记录', 'Nothing recorded this day');
  String get myNote => _pick('我写的', 'Mine');
  String get partnerNote => _pick('TA 写的', 'Theirs');
  String get partnerNoteHint =>
      _pick('TA 这部分由课程版模拟生成', 'Their side is simulated in this build');

  String memoryStats(int sameDays, int streak) {
    if (lang == 'ru') {
      return 'В унисон $sameDays дн. · $streak дн. подряд';
    }
    return _pick(
      '本月同频 $sameDays 天 · 连续记录 $streak 天',
      '$sameDays in tune this month · $streak-day streak',
    );
  }
  String get sameDayTag => _pick('同频', 'In tune');
  String get apartDayTag => _pick('错位', 'Drifting');

  String syncLine(Mood? mine, Mood? theirs) {
    if (mine == null && theirs == null) return '';
    if (mine == null) return _pick('这天只有 TA 写了', 'Only they wrote this day');
    if (theirs == null) return _pick('这天只有你写了', 'Only you wrote this day');
    if (mine == theirs) {
      return lang == 'ru'
          ? 'Сегодня в унисон — оба ${mood(mine)}'
          : _pick('今天同频，你们都是${mood(mine)}', 'In tune today — both ${mood(mine)}');
    }
    if (lang == 'ru') {
      return 'Немного врозь — ты ${mood(mine)}, они ${mood(theirs)}';
    }
    return _pick(
      '今天有点错位：你${mood(mine)}，TA ${mood(theirs)}',
      'A little apart — you ${mood(mine)}, them ${mood(theirs)}',
    );
  }

  String get mineToday => _pick('我的今天', 'My day');
  String get theirWhisper => _pick('TA 写给你', 'From them');
  String get mineMissing =>
      _pick('这一天你还没有写，去记录里补上', 'Nothing from you this day');
  String get partnerMissing =>
      _pick('TA 那天没有留下什么', 'They left nothing this day');

  // 配对页
  String get pairTitle => _pick('配对', 'Pair');
  String get myInviteCode => _pick('我的邀请码', 'My invite code');
  String get inviteCodeHint =>
      _pick('把邀请码发给 TA，两个人就能看到同一片天空', 'Share it so you share one sky');
  String get inputInvite => _pick('输入对方的邀请码', "Enter their code");
  String get pairNow => _pick('配对', 'Pair now');
  String get pairSuccess => _pick('配对成功，天空连起来了', 'Paired — skies connected');
  String get pairInvalid => _pick('请输入 4 位数字邀请码', 'Enter the 4-digit code');
  String get pairSelf =>
      _pick('这是你自己的邀请码', 'That is your own code');
  String pairedDays(int days) {
    if (lang == 'ru') return 'Связаны · $days дн. вместе';
    return _pick('已配对 · 一起 $days 天', 'Paired · $days days together');
  }
  String get unpair => _pick('解除配对', 'Unpair');
  String get unpairConfirm => _pick(
        '解除后 TA 的心情和日历里的记录都会隐藏，确定吗？',
        'Their mood and calendar entries will be hidden. Continue?',
      );
  String get cancel => _pick('取消', 'Cancel');
  String get confirm => _pick('确定', 'Confirm');
  String get pairNote => _pick(
        '配对只在本机生效，课程版用模拟数据替代服务器。',
        'Pairing lives on this device; the course build mocks the server.',
      );
  String get regenerate => _pick('换一个', 'New code');
  String get copy => _pick('复制', 'Copy');
  String get copied => _pick('邀请码已复制', 'Code copied');

  // 设置页
  String get settingsTitle => _pick('设置', 'Settings');
  String get language => _pick('界面语言', 'Language');
  String get languageZh => _pick('中文', 'Chinese');
  String get languageEn => _pick('英文', 'English');
  String get languageRu => _pick('俄语', 'Russian');
  String get myCity => _pick('我的城市', 'My city');
  String get partnerCity => _pick('TA 的城市', 'Their city');
  String get worldSwitch => _pick('世界心情', 'World mood');
  String get worldSwitchHint =>
      _pick('首页和世界页显示四座城市的天气', 'Show four cities on home and world');
  String get dataSection => _pick('数据', 'Data');
  String get clearData => _pick('清空本地数据', 'Clear local data');
  String get clearDataConfirm => _pick(
        '会删除所有心情记录和配对信息，无法恢复。',
        'All moods, notes and pairing will be deleted.',
      );
  String get cleared => _pick('本地数据已清空', 'Local data cleared');
  String get storageNote => _pick(
        '记录、配对、缓存都存在本机 shared_preferences 里，换设备不会自动同步。',
        'Entries, pairing and cache live in shared_preferences on this device.',
      );
  String get notSet => _pick('未设置', 'Not set');
  String get pickCity => _pick('选择城市', 'Choose a city');

  // 通用
  String get back => _pick('返回', 'Back');
  String get close => _pick('关闭', 'Close');
  String get todayRecorded => _pick('今天已经记过', 'Recorded today');
  String get unrecorded => _pick('今天还没记', 'Not recorded yet');
  String get days => _pick('天', 'd');
  String get hoursAgo => _pick('分钟前更新', 'min ago');
}

/// 英文文案到俄语的对照表。带参数的句子在方法里单独处理。
const Map<String, String> _ru = {
  'a weather station for two': 'погодная станция для двоих',
  'Sky': 'Небо',
  'Record': 'Запись',
  'Memories': 'Воспоминания',
  'Our Sky': 'Наше небо',
  'Me': 'Я',
  'Them': 'Партнёр',
  'Not paired yet — pair now': 'Пока не связаны',
  'Waiting': 'Ждём пару',
  'World mood': 'Мир',
  'Sunny': 'Солнечно',
  'Cloudy': 'Пасмурно',
  'Rainy': 'Дождь',
  'Storm': 'Гроза',
  'Snowy': 'Снег',
  'No weather here yet': 'Здесь пока нет погоды',
  'Their sky is not connected yet': 'Их небо ещё не связано',
  'The sun is out here': 'Здесь выглянуло солнце',
  'Clouds are gathering here': 'Здесь сгущаются облака',
  'It is raining here': 'Здесь идёт дождь',
  'Thunder over here': 'Здесь гроза',
  'It is snowing here': 'Здесь идёт снег',
  'The sun is out on your side': 'У тебя выглянуло солнце',
  'Clouds are gathering there': 'У тебя сгущаются облака',
  'It is raining on your side': 'У тебя идёт дождь',
  'Thunder over there': 'У тебя гроза',
  'It is snowing there': 'У тебя идёт снег',
  'Two cities, two time zones, one sky':
      'Два города, два часовых пояса, одно небо',
  'Part of the sky is from cache': 'Часть неба из кэша',
  'Tap to pair': 'Нажми, чтобы связать',
  'Their sky is still empty': 'Их небо пока пустое',
  'min ago': 'мин назад',
  'Just updated': 'Только что обновлено',
  'Mobile App Development · Lesson 10 / 11':
      'Мобильная разработка · Уроки 10 / 11',
  'Record today': 'Запись дня',
  "Today's mood": 'Настроение дня',
  'A line about today, or how you feel…':
      'Строка о дне или о том, что чувствуешь…',
  'City': 'Город',
  'Local time': 'Местное время',
  'Saved locally, then synced to them (simulated)':
      'Сохраняется локально, затем синхронизируется (имитация)',
  'Send to the sky': 'Отправить в небо',
  'Update today': 'Обновить сегодня',
  'Already recorded today — edit it': 'Сегодня уже записано — можно изменить',
  'Pick a mood first': 'Сначала выбери настроение',
  'Write a line before sending': 'Напиши строку перед отправкой',
  'Saved and synced': 'Сохранено и отправлено',
  'Up to 80 characters': 'До 80 символов',
  "Today's world mood": 'Настроение мира сегодня',
  'Four cities, one shared day, seen as a mood cross-section':
      'Четыре города, один день — срез настроения',
  'Fetching the sky…': 'Загружаем небо…',
  'Sky not reachable': 'Небо недоступно',
  'Retry': 'Повторить',
  'Last saved sky': 'Сохранённое небо',
  'Updated': 'Обновлено',
  'Pull down to reconnect': 'Потяни вниз, чтобы обновить',
  'World mood is off — enable it in settings':
      'Настроение мира выключено — включи в настройках',
  'World mood borrows local weather as a metaphor, not real user data.':
      'Настроение мира — метафора местной погоды, а не данные пользователей.',
  'Clear': 'Ясно',
  'Overcast': 'Пасмурно',
  'Rain': 'Дождь',
  'Memory calendar': 'Календарь воспоминаний',
  'Tap a day to see both sides': 'Нажми на день — увидишь оба настроения',
  'Two notes on one day': 'Две записи в один день — значит вместе',
  'Today': 'Сегодня',
  'Nothing recorded this day': 'В этот день записей нет',
  'Mine': 'Моя запись',
  'Theirs': 'Их запись',
  'Their side is simulated in this build':
      'Их сторона сгенерирована в учебной версии',
  'In tune': 'В унисон',
  'Drifting': 'Не совпали',
  'Only they wrote this day': 'В этот день писали только они',
  'Only you wrote this day': 'В этот день писал только ты',
  'My day': 'Мой день',
  'From them': 'От них',
  'Nothing from you this day': 'В этот день ты ещё не писал',
  'They left nothing this day': 'Они ничего не оставили в этот день',
  'Pair': 'Связать',
  'My invite code': 'Мой код',
  'Share it so you share one sky': 'Отправь код, чтобы увидеть одно небо',
  'Enter their code': 'Введи их код',
  'Pair now': 'Связать',
  'Paired — skies connected': 'Связано — небеса соединились',
  'Enter the 4-digit code': 'Введи 4 цифры кода',
  'That is your own code': 'Это твой собственный код',
  'Unpair': 'Отвязать',
  'Their mood and calendar entries will be hidden. Continue?':
      'Их настроение и записи будут скрыты. Продолжить?',
  'Cancel': 'Отмена',
  'Confirm': 'ОК',
  'Pairing lives on this device; the course build mocks the server.':
      'Связка хранится на этом устройстве; сервер имитируется.',
  'New code': 'Другой код',
  'Copy': 'Копировать',
  'Code copied': 'Код скопирован',
  'Settings': 'Настройки',
  'Language': 'Язык',
  'Chinese': 'Китайский',
  'English': 'Английский',
  'Russian': 'Русский',
  'My city': 'Мой город',
  'Their city': 'Их город',
  'Show four cities on home and world':
      'Четыре города на главной и в мире',
  'Data': 'Данные',
  'Clear local data': 'Очистить данные',
  'All moods, notes and pairing will be deleted.':
      'Все настроения, записи и связка будут удалены.',
  'Local data cleared': 'Данные очищены',
  'Entries, pairing and cache live in shared_preferences on this device.':
      'Записи, связка и кэш хранятся в shared_preferences на устройстве.',
  'Not set': 'Не задан',
  'Choose a city': 'Выбери город',
  'Back': 'Назад',
  'Close': 'Закрыть',
  'Recorded today': 'Сегодня записано',
  'Not recorded yet': 'Сегодня ещё нет записи',
  'd': 'дн.',
};
