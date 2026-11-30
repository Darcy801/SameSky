import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_text.dart';
import '../state/settings_model.dart';
import '../state/sky_model.dart';
import '../theme/sky_theme.dart';
import '../widgets/common.dart';

class PairPage extends StatefulWidget {
  const PairPage({super.key});

  @override
  State<PairPage> createState() => _PairPageState();
}

class _PairPageState extends State<PairPage> {
  final TextEditingController _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _copy(AppText t, String code) async {
    await Clipboard.setData(ClipboardData(text: 'SKY-$code'));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.copied)));
  }

  Future<void> _pair(AppText t) async {
    final sky = context.read<SkyModel>();
    final error = sky.pairError(_code.text);
    if (error != null) {
      setState(() => _error = error == 'self' ? t.pairSelf : t.pairInvalid);
      return;
    }
    await sky.pairWith(_code.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _code.clear();
      _error = null;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(t.pairSuccess)));
  }

  Future<void> _unpair(AppText t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.unpair),
        content: Text(t.unpairConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              t.confirm,
              style: const TextStyle(color: Color(0xFFD2687E)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<SkyModel>().unpair();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final sky = context.watch<SkyModel>();
    final t = AppText(settings.english);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FA),
      appBar: AppBar(title: Text(t.pairTitle)),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7FAFD), Color(0xFFFDF1F6)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            SoftCard(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEAF5FD), Color(0xFFFCEAF1)],
              ),
              child: Column(
                children: [
                  Text(
                    t.myInviteCode,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: SkyColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'SKY-${sky.ownCode.isEmpty ? '----' : sky.ownCode}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: SkyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.inviteCodeHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: SkyColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () => _copy(t, sky.ownCode),
                        icon: const Icon(Icons.copy_rounded, size: 15),
                        label: Text(
                          t.copy,
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: SkyColors.inkSoft,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: () async {
                          await sky.regenerateCode();
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(
                          t.regenerate,
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: SkyColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (sky.paired)
              SoftCard(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: SkyColors.blueDeep.withValues(alpha: 0.16),
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 17,
                            color: SkyColors.blueDeep,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.pairedDays(sky.pairedDays),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: SkyColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'TA · SKY-${sky.partnerCode}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: SkyColors.inkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _unpair(t),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFD2687E),
                          minimumSize: const Size(0, 36),
                        ),
                        child: Text(
                          t.unpair,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              SoftCard(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.inputInvite,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: SkyColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      onSubmitted: (_) => _pair(t),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 10,
                        color: SkyColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: '0000',
                        hintStyle: const TextStyle(
                          fontSize: 22,
                          letterSpacing: 10,
                          color: SkyColors.inkFaint,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF4F8FB),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFD2687E),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    GradientButton(
                      label: t.pairNow,
                      icon: Icons.link_rounded,
                      onPressed: () => _pair(t),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              t.pairNote,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                height: 1.6,
                color: SkyColors.inkFaint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
