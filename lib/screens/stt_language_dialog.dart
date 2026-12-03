import 'package:flutter/material.dart';
import '../main.dart';
import '../services/locale_service.dart';
import '../services/stt_language_choice.dart';
import '../services/stt_locale.dart';

String _t(String tr, String en, String ar) =>
    LocaleService.instance.tr(tr, en, ar);

/// Menu ⋮ → Voice recognition language. Automatic tries the languages one by
/// one and keeps whichever counts for this user; a fixed choice is the escape
/// hatch. Opened from the home menu and from the counter's "not counted?"
/// snackbar; the counter re-reads the choice when it opens or when this
/// dialog closes there.
Future<void> showSttLanguageDialog(BuildContext context) async {
  var choice = await SttLanguageChoice.load();
  if (!context.mounted) return;
  // Languages are shown by their own name, readable whatever the app language.
  final labels = <String, String>{
    kSttAuto: _t('Otomatik (önerilen)', 'Automatic (recommended)',
        'تلقائي (موصى به)'),
    kSttArabic: 'العربية',
    kSttTurkish: 'Türkçe',
    kSttIndonesian: 'Bahasa Indonesia',
    kSttUrdu: 'اردو',
    kSttEnglish: 'English',
    kSttFrench: 'Français',
  };
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text(_t('Ses tanıma dili', 'Voice recognition language',
            'لغة التعرف على الصوت')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t(
                    'Zikriniz sayılmıyor mu? Başka bir dil deneyin. Arapça telaffuzla okuyorsanız "Arapça"yı seçin.',
                    'Not counting your dhikr? Try another language. Choose "Arabic" if you say it with Arabic pronunciation.',
                    'الذكر لا يُحتسب؟ جرّب لغة أخرى. اختر "العربية" إذا كنت تنطقه بالنطق العربي.'),
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              for (final c in kSttChoices)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    c == choice
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AppColors.greenMid,
                  ),
                  title: Text(labels[c] ?? c),
                  onTap: () async {
                    await SttLanguageChoice.save(c);
                    setSt(() => choice = c);
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t('Kapat', 'Close', 'إغلاق')),
          ),
        ],
      ),
    ),
  );
}
