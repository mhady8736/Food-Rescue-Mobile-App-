import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

/// The photo credits (same as the website's public/images/CREDITS.md, copied to
/// assets/images/CREDITS.md). Unsplash photos are free under the Unsplash License;
/// the three project photos were generated for Food Rescue.
const _unsplash = [
  ('step-post', 'Huy Phan', 'https://unsplash.com/photos/sQg28nQnCTA'),
  ('step-reserve', 'Tamas Tuzes-Katai', 'https://unsplash.com/photos/rEn-AdBr3Ig'),
  ('step-pickup', 'Gabriel', 'https://unsplash.com/photos/KVoeW3Pp1zg'),
  ('food/bakery', 'Eric Prouzet', 'https://unsplash.com/photos/Q7b7nURc0YE'),
  ('food/fruits_vegetables', 'Noah Buisson', 'https://unsplash.com/photos/XPltBlxfChk'),
  ('food/cooked_meals', 'Ella Olsson', 'https://unsplash.com/photos/sosOqjx31Go'),
  ('food/meat_poultry', 'JK Sloan', 'https://unsplash.com/photos/9zLa37VNL38'),
  ('food/dairy', 'Jason Murphy', 'https://unsplash.com/photos/GBmqt8_zMVc'),
  ('food/canned_goods', 'Ray Shrewsberry', 'https://unsplash.com/photos/bhni1zsPiio'),
  ('food/dry_goods', 'Laura C. (cropped)', 'https://unsplash.com/photos/NMF5sEaHUmo'),
  ('food/beverages', 'Toa Heftiba', 'https://unsplash.com/photos/Kx8DDqb6Wbw'),
  ('food/other', 'Annie Spratt', 'https://unsplash.com/photos/g_0SNlDJaWQ'),
];

/// Opens the list of photographers with links to their photos.
Future<void> showPhotoCredits(BuildContext context) {
  final l10n = context.l10n;
  final text = Theme.of(context).textTheme;
  void open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(l10n.photoCredits, style: text.titleLarge),
          const SizedBox(height: 8),
          Text(l10n.creditsGenerated, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
          const SizedBox(height: 12),
          Text(l10n.creditsUnsplash, style: text.bodyMedium!.copyWith(color: AppColors.muted)),
          TextButton(onPressed: () => open('https://unsplash.com/license'), child: const Text('unsplash.com/license')),
          for (final (file, author, url) in _unsplash)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/$file.webp',
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  cacheWidth: 144,
                ),
              ),
              title: Text(author),
              subtitle: Text('Unsplash', textDirection: TextDirection.ltr),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => open(url),
            ),
        ],
      ),
    ),
  );
}
