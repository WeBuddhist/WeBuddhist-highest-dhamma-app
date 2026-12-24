import Flutter
import UIKit
import airbridge_flutter_sdk

/// Reports Airbridge links to the Airbridge SDK. Under the UIScene lifecycle iOS
/// delivers opened URLs and universal links here, not to the app delegate.
///
/// Every event also goes to `super`, which Flutter needs to connect its engine
/// and which forwards links to plugins (app_links, Google sign-in, Firebase).
/// An Airbridge link still opens only once: the Dart app_links handler ignores
/// links that are not first-party (`DeepLinkRouter.isFirstPartyAppLink`).
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)

    // Cold start: the link that launched the app arrives only here.
    let urls = connectionOptions.urlContexts.map(\.url)
      + connectionOptions.userActivities.compactMap(\.webpageURL)
    if urls.contains(where: isAirbridgeLink) {
      AirbridgeFlutter.trackDeeplink(connectionOptions: connectionOptions)
    }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)

    let airbridgeContexts = URLContexts.filter { isAirbridgeLink($0.url) }
    if !airbridgeContexts.isEmpty {
      AirbridgeFlutter.trackDeeplink(openURLContexts: airbridgeContexts)
    }
  }

  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    super.scene(scene, continue: userActivity)

    if let url = userActivity.webpageURL, isAirbridgeLink(url) {
      AirbridgeFlutter.trackDeeplink(userActivity: userActivity)
    }
  }

  private func isAirbridgeLink(_ url: URL) -> Bool {
    let scheme = url.scheme?.lowercased() ?? ""
    let host = url.host?.lowercased() ?? ""
    let brandScheme = Bundle.main.object(forInfoDictionaryKey: "BRAND_LINK_SCHEME") as? String
    return scheme == brandScheme
      || host == "join.webuddhist.com"
      || host.hasSuffix(".airbridge.io")
      || host.hasSuffix(".abr.ge")
  }
}
