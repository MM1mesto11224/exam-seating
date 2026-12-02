import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactLink {
  final String label;
  final String hint;
  final IconData icon;
  final Color color;
  final String url;
  final String copyText;
  const ContactLink(
      this.label, this.hint, this.icon, this.color, this.url, this.copyText);
}

const contacts = <ContactLink>[
  ContactLink('اتصال', '0944943481', Icons.call, Color(0xFF2E7D32),
      'tel:0944943481', '0944943481'),
  ContactLink('واتساب (الرقم)', '0944943481', Icons.chat,
      Color(0xFF25D366), 'https://wa.me/963944943481', '0944943481'),
  ContactLink('واتساب (المعرّف)', '@mohammed1mesto', Icons.alternate_email,
      Color(0xFF128C7E), 'https://wa.me/mohammed1mesto', '@mohammed1mesto'),
  ContactLink('تيليغرام', '@Mohammed_Mesto', Icons.send,
      Color(0xFF229ED9), 'https://t.me/Mohammed_Mesto', '@Mohammed_Mesto'),
  ContactLink(
      'فيسبوك',
      'صفحتي على فيسبوك',
      Icons.facebook,
      Color(0xFF1877F2),
      'https://www.facebook.com/share/1Dkdeasus6/',
      'https://www.facebook.com/share/1Dkdeasus6/'),
];

/// يفتح الرابط، وإن تعذّر (مثلاً الاتصال على الحاسوب) ينسخ القيمة إلى الحافظة
Future<void> openContact(BuildContext context, ContactLink c) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(c.url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) {
    await Clipboard.setData(ClipboardData(text: c.copyText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر الفتح، نُسخ: ${c.copyText}')),
      );
    }
  }
}

/// شريط أسفل التطبيق: العبارة + رموز التواصل
class CreditFooter extends StatelessWidget {
  const CreditFooter({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('هذا من عمل أ. محمد مسطو',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              for (final c in contacts)
                IconButton(
                  tooltip: '${c.label}: ${c.hint}',
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                  color: c.color,
                  icon: Icon(c.icon),
                  onPressed: () => openContact(context, c),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صفحة «حول» من القائمة
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset('assets/icon/icon.png', width: 96, height: 96),
          ),
        ),
        const SizedBox(height: 8),
        Text('توزيع الطلاب على القاعات الامتحانية',
            textAlign: TextAlign.center, style: t.headlineSmall),
        const SizedBox(height: 4),
        Text('تطبيق مجاني ومفتوح المصدر',
            textAlign: TextAlign.center, style: t.bodyMedium),
        const SizedBox(height: 20),
        Text('هذا من عمل أ. محمد مسطو',
            textAlign: TextAlign.center, style: t.titleMedium),
        const SizedBox(height: 16),
        const Divider(),
        Text('للتواصل', textAlign: TextAlign.center, style: t.titleSmall),
        const SizedBox(height: 8),
        for (final c in contacts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
              icon: Icon(c.icon, color: c.color),
              label: Text('${c.label}   ${c.hint}'),
              onPressed: () => openContact(context, c),
            ),
          ),
      ],
    );
  }
}
