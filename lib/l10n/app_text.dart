import '../models/sky_entry.dart';

/// 中、英、泰三语文案。语言切换直接换一个 AppText 实例，页面不需要重建模型。
/// 泰语是一带一路沿线的非通用语种，用来满足课程的大作业要求。
class AppText {
  const AppText(this.lang);

  /// 'zh' / 'en' / 'th'
  final String lang;

  /// 日期、城市名这类格式化文本沿用英文写法。
  bool get english => lang != 'zh';

  String _pick(String zh, String en) {
    if (lang == 'th') return _th[en] ?? en;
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
    if (lang == 'th') return 'วันที่ $days ใต้ท้องฟ้าเดียวกัน';
    return _pick('一起记录的第 $days 天', 'Day $days under one sky');
  }
  String get notPaired =>
      _pick('还没有配对，去配对吧', 'Not paired yet — pair now');
  String get waitingPair => _pick('等待配对', 'Waiting');

  String recordedToday(int count) {
    if (lang == 'th') return 'วันนี้ $count/1';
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
    if (lang == 'th') {
      return 'ตรงกัน $sameDays วัน · ต่อเนื่อง $streak วัน';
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
      return lang == 'th'
          ? 'วันนี้ตรงกัน ทั้งคู่${mood(mine)}'
          : _pick('今天同频，你们都是${mood(mine)}', 'In tune today — both ${mood(mine)}');
    }
    if (lang == 'th') {
      return 'วันนี้ต่างกัน คุณ${mood(mine)} เขา${mood(theirs)}';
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
    if (lang == 'th') return 'เชื่อมต่อแล้ว · ด้วยกัน $days วัน';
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
  String get languageTh => _pick('泰语', 'Thai');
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

/// 英文文案到泰语的对照表。带参数的句子在方法里单独处理。
const Map<String, String> _th = {
  'a weather station for two': 'สถานีอากาศของสองเรา',
  'Sky': 'ท้องฟ้า',
  'Record': 'บันทึก',
  'Memories': 'ความทรงจำ',
  'Our Sky': 'ท้องฟ้าของเรา',
  'Me': 'ฉัน',
  'Them': 'เขา',
  'Not paired yet — pair now': 'ยังไม่ได้เชื่อมต่อ',
  'Waiting': 'รอคู่',
  'World mood': 'อารมณ์โลก',
  'Sunny': 'แดดออก',
  'Cloudy': 'มีเมฆ',
  'Rainy': 'ฝนตก',
  'Storm': 'พายุฝน',
  'Snowy': 'หิมะ',
  'No weather here yet': 'ที่นี่ยังไม่มีข้อมูลอากาศ',
  'Their sky is not connected yet': 'ท้องฟ้าของเขายังไม่เชื่อมต่อ',
  'The sun is out here': 'ที่นี่แดดออก',
  'Clouds are gathering here': 'ที่นี่เมฆเริ่มตั้ง',
  'It is raining here': 'ที่นี่ฝนตก',
  'Thunder over here': 'ที่นี่มีฟ้าผ่า',
  'It is snowing here': 'ที่นี่หิมะตก',
  'The sun is out on your side': 'ทางนั้นแดดออก',
  'Clouds are gathering there': 'ทางนั้นเมฆเริ่มตั้ง',
  'It is raining on your side': 'ทางนั้นฝนตก',
  'Thunder over there': 'ทางนั้นมีฟ้าผ่า',
  'It is snowing there': 'ทางนั้นหิมะตก',
  'Two cities, two time zones, one sky': 'สองเมือง สองเขตเวลา หนึ่งท้องฟ้า',
  'Part of the sky is from cache': 'บางส่วนของท้องฟ้ามาจากแคช',
  'Tap to pair': 'แตะเพื่อเชื่อมต่อ',
  'Their sky is still empty': 'ท้องฟ้าของเขายังว่าง',
  'min ago': 'นาทีที่แล้ว',
  'Just updated': 'เพิ่งอัปเดต',
  'Mobile App Development · Lesson 10 / 11': 'การพัฒนาแอปมือถือ · บทที่ 10 / 11',
  'Record today': 'บันทึกวันนี้',
  'Today\'s mood': 'อารมณ์วันนี้',
  'A line about today, or how you feel…': 'เขียนถึงวันนี้ หรือความรู้สึกของคุณ…',
  'City': 'เมือง',
  'Local time': 'เวลาท้องถิ่น',
  'Saved locally, then synced to them (simulated)': 'บันทึกในเครื่องก่อน แล้วจึงซิงก์ให้เขา (จำลอง)',
  'Send to the sky': 'ส่งขึ้นท้องฟ้า',
  'Update today': 'อัปเดตวันนี้',
  'Already recorded today — edit it': 'วันนี้บันทึกแล้ว แก้ไขได้',
  'Pick a mood first': 'เลือกอารมณ์ก่อน',
  'Write a line before sending': 'เขียนข้อความก่อนส่ง',
  'Saved and synced': 'บันทึกและซิงก์แล้ว',
  'Up to 80 characters': 'ไม่เกิน 80 ตัวอักษร',
  'Today\'s world mood': 'อารมณ์โลกวันนี้',
  'Four cities, one shared day, seen as a mood cross-section': 'สี่เมือง หนึ่งวัน ภาพตัดขวางของอารมณ์',
  'Fetching the sky…': 'กำลังโหลดท้องฟ้า…',
  'Sky not reachable': 'ติดต่อท้องฟ้าไม่ได้',
  'Retry': 'ลองใหม่',
  'Last saved sky': 'ท้องฟ้าที่บันทึกไว้',
  'Updated': 'อัปเดตแล้ว',
  'Pull down to reconnect': 'ดึงลงเพื่อเชื่อมต่อใหม่',
  'World mood is off — enable it in settings': 'ปิดอารมณ์โลกอยู่ เปิดได้ในการตั้งค่า',
  'World mood borrows local weather as a metaphor, not real user data.': 'อารมณ์โลกเปรียบเทียบจากอากาศท้องถิ่น ไม่ใช่ข้อมูลผู้ใช้จริง',
  'Clear': 'ฟ้าใส',
  'Overcast': 'ฟ้าหลัว',
  'Rain': 'ฝน',
  'Memory calendar': 'ปฏิทินความทรงจำ',
  'Tap a day to see both sides': 'แตะวันเพื่อดูทั้งสองฝ่าย',
  'Two notes on one day': 'สองบันทึกในหนึ่งวัน',
  'Today': 'วันนี้',
  'Nothing recorded this day': 'วันนี้ยังไม่มีบันทึก',
  'Mine': 'ของฉัน',
  'Theirs': 'ของเขา',
  'Their side is simulated in this build': 'ฝั่งของเขาจำลองขึ้นในเวอร์ชันเรียน',
  'In tune': 'ตรงกัน',
  'Drifting': 'ไม่ตรงกัน',
  'Only they wrote this day': 'วันนี้มีแต่เขาที่เขียน',
  'Only you wrote this day': 'วันนี้มีแต่คุณที่เขียน',
  'My day': 'วันของฉัน',
  'From them': 'จากเขา',
  'Nothing from you this day': 'วันนี้คุณยังไม่ได้เขียน',
  'They left nothing this day': 'วันนี้เขาไม่ได้ทิ้งข้อความไว้',
  'Pair': 'เชื่อมต่อ',
  'My invite code': 'รหัสของฉัน',
  'Share it so you share one sky': 'ส่งรหัสให้เขาเพื่อใช้ท้องฟ้าเดียวกัน',
  'Enter their code': 'กรอกรหัสของเขา',
  'Pair now': 'เชื่อมต่อ',
  'Paired — skies connected': 'เชื่อมต่อแล้ว ท้องฟ้าตรงกัน',
  'Enter the 4-digit code': 'กรอกรหัส 4 หลัก',
  'That is your own code': 'นี่คือรหัสของคุณเอง',
  'Unpair': 'ยกเลิกการเชื่อมต่อ',
  'Their mood and calendar entries will be hidden. Continue?': 'อารมณ์และบันทึกของเขาจะถูกซ่อน ดำเนินการต่อ?',
  'Cancel': 'ยกเลิก',
  'Confirm': 'ยืนยัน',
  'Pairing lives on this device; the course build mocks the server.': 'การเชื่อมต่อเก็บไว้ในเครื่องนี้ เวอร์ชันเรียนจำลองเซิร์ฟเวอร์',
  'New code': 'รหัสใหม่',
  'Copy': 'คัดลอก',
  'Code copied': 'คัดลอกรหัสแล้ว',
  'Settings': 'ตั้งค่า',
  'Language': 'ภาษา',
  'Chinese': 'จีน',
  'English': 'อังกฤษ',
  'Thai': 'ไทย',
  'My city': 'เมืองของฉัน',
  'Their city': 'เมืองของเขา',
  'Show four cities on home and world': 'แสดงสี่เมืองบนหน้าหลักและหน้าโลก',
  'Data': 'ข้อมูล',
  'Clear local data': 'ล้างข้อมูลในเครื่อง',
  'All moods, notes and pairing will be deleted.': 'อารมณ์ บันทึก และการเชื่อมต่อจะถูกลบทั้งหมด',
  'Local data cleared': 'ล้างข้อมูลแล้ว',
  'Entries, pairing and cache live in shared_preferences on this device.': 'บันทึก การเชื่อมต่อ และแคชอยู่ใน shared_preferences ของเครื่องนี้',
  'Not set': 'ยังไม่ตั้ง',
  'Choose a city': 'เลือกเมือง',
  'Back': 'ย้อนกลับ',
  'Close': 'ปิด',
  'Recorded today': 'วันนี้บันทึกแล้ว',
  'Not recorded yet': 'วันนี้ยังไม่บันทึก',
  'd': 'วัน',
};
