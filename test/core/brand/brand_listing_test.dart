// Where people get the app: a community app never points at WeBuddhist's store
// listings, and one that isn't listed yet doesn't offer to share itself.
import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/constants/app_config.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/core/services/upgrade/app_upgrade_service.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/home_share_prompt.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only WeBuddhist links to WeBuddhist\'s listings', () {
    const listings = [
      AppConfig.airbridgeTrackingLink,
      AppConfig.appStoreUrl,
      AppConfig.playStoreUrl,
    ];
    for (final url in listings) {
      expect(
        url.contains('webuddhist') || url.contains('org.pecha.app'),
        Brand.id == 'webuddhist',
        reason: url,
      );
    }
  });

  test('the update screen opens this app\'s own listing', () {
    expect(AppUpgradeService.storeUrl, Brand.playStoreUrl);
  });

  testWidgets('the home prompt offers sharing only with a link to share', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: HomeSharePrompt()),
        ),
      ),
    );

    expect(
      find.byIcon(AppAssets.share),
      Brand.shareUrl.isEmpty ? findsNothing : findsOneWidget,
    );
    expect(find.byIcon(AppAssets.feedback), findsOneWidget);
  });
}
