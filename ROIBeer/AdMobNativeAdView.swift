import SwiftUI
import UIKit
import GoogleMobileAds

@MainActor
private final class AdMobNativeAdLoader: NSObject, ObservableObject, @preconcurrency AdLoaderDelegate, @preconcurrency NativeAdLoaderDelegate, NativeAdDelegate {
    @Published private(set) var nativeAd: NativeAd?

    private var adLoader: AdLoader?
    private var didRequestAd = false

    func loadIfNeeded() {
        guard AdMobConsentManager.sharedCanRequestAds,
              !didRequestAd,
              nativeAd == nil else { return }

        didRequestAd = true
        let loader = AdLoader(
            adUnitID: AdMobConfig.nativeAdUnitID,
            rootViewController: UIApplication.shared.topMostViewController,
            adTypes: [.native],
            options: nil
        )
        loader.delegate = self
        adLoader = loader
        loader.load(Request())
    }

    func adLoader(_ adLoader: AdLoader, didReceive nativeAd: NativeAd) {
        nativeAd.delegate = self
        self.nativeAd = nativeAd
#if DEBUG
        print("AdMob native ad loaded for unit: \(AdMobConfig.nativeAdUnitID)")
#endif
    }

    func adLoader(_ adLoader: AdLoader, didFailToReceiveAdWithError error: Error) {
#if DEBUG
        print("AdMob native ad failed to load: \(error.localizedDescription)")
#endif
        // Avoid immediate retry loops; the next view lifecycle can initiate a new request.
        didRequestAd = false
        self.adLoader = nil
    }
}

/// Clearly labeled native-ad card. Ad assets are registered with the Google Mobile Ads SDK.
struct AdMobNativeAdCard: View {
    @EnvironmentObject private var consentManager: AdMobConsentManager
    @StateObject private var loader = AdMobNativeAdLoader()

    var body: some View {
        Group {
            if consentManager.canLoadAds, let nativeAd = loader.nativeAd {
                NativeAdAssetsView(nativeAd: nativeAd)
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
                    .padding(12)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Advertisement")
            }
        }
        .task(id: consentManager.canLoadAds) {
            guard consentManager.canLoadAds else { return }
            loader.loadIfNeeded()
        }
    }
}

private struct NativeAdAssetsView: UIViewRepresentable {
    let nativeAd: NativeAd

    func makeUIView(context: Context) -> GoogleMobileAds.NativeAdView {
        let adView = GoogleMobileAds.NativeAdView()
        adView.backgroundColor = .clear

        let attribution = UILabel()
        attribution.text = "Ad"
        attribution.font = .systemFont(ofSize: 11, weight: .bold)
        attribution.textColor = .secondaryLabel
        attribution.backgroundColor = .tertiarySystemBackground
        attribution.textAlignment = .center
        attribution.layer.cornerRadius = 5
        attribution.clipsToBounds = true
        attribution.widthAnchor.constraint(greaterThanOrEqualToConstant: 24).isActive = true

        // The SDK inserts AdChoices. Keep the upper-right corner free of other assets.
        let adChoicesSpacer = UIView()
        adChoicesSpacer.widthAnchor.constraint(equalToConstant: 34).isActive = true

        let attributionRow = UIStackView(arrangedSubviews: [attribution, UIView(), adChoicesSpacer])
        attributionRow.axis = .horizontal
        attributionRow.alignment = .center
        attributionRow.spacing = 8

        let iconView = UIImageView()
        iconView.contentMode = .scaleAspectFit
        iconView.clipsToBounds = true
        iconView.layer.cornerRadius = 8
        iconView.widthAnchor.constraint(equalToConstant: 44).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 44).isActive = true

        let headlineView = UILabel()
        headlineView.font = .systemFont(ofSize: 16, weight: .semibold)
        headlineView.textColor = .label
        headlineView.numberOfLines = 2

        let advertiserView = UILabel()
        advertiserView.font = .systemFont(ofSize: 12)
        advertiserView.textColor = .secondaryLabel
        advertiserView.numberOfLines = 1

        let titleStack = UIStackView(arrangedSubviews: [headlineView, advertiserView])
        titleStack.axis = .vertical
        titleStack.spacing = 3

        let header = UIStackView(arrangedSubviews: [iconView, titleStack])
        header.axis = .horizontal
        header.alignment = .center
        header.spacing = 10

        let mediaView = MediaView()
        mediaView.contentMode = .scaleAspectFill
        mediaView.clipsToBounds = true
        mediaView.layer.cornerRadius = 12
        mediaView.backgroundColor = .tertiarySystemBackground
        let mediaHeight = mediaView.heightAnchor.constraint(equalToConstant: 116)
        mediaHeight.priority = .defaultHigh

        let bodyView = UILabel()
        bodyView.font = .systemFont(ofSize: 13)
        bodyView.textColor = .secondaryLabel
        bodyView.numberOfLines = 2

        let callToActionView = UIButton(type: .system)
        var ctaConfiguration = UIButton.Configuration.filled()
        ctaConfiguration.contentInsets = NSDirectionalEdgeInsets(
            top: 9, leading: 14, bottom: 9, trailing: 14
        )
        ctaConfiguration.baseBackgroundColor = .systemYellow
        ctaConfiguration.baseForegroundColor = .black
        ctaConfiguration.cornerStyle = .medium
        ctaConfiguration.titleTextAttributesTransformer =
            UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = .systemFont(ofSize: 15, weight: .semibold)
                return outgoing
            }
        callToActionView.configuration = ctaConfiguration
        callToActionView.contentHorizontalAlignment = .center

        let stack = UIStackView(arrangedSubviews: [
            attributionRow, header, mediaView, bodyView, callToActionView
        ])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        adView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: adView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: adView.trailingAnchor),
            stack.topAnchor.constraint(equalTo: adView.topAnchor),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: adView.bottomAnchor),
            mediaHeight
        ])

        adView.headlineView = headlineView
        adView.bodyView = bodyView
        adView.iconView = iconView
        adView.advertiserView = advertiserView
        adView.mediaView = mediaView
        adView.callToActionView = callToActionView

        configure(adView, with: nativeAd)
        return adView
    }

    func updateUIView(_ uiView: GoogleMobileAds.NativeAdView, context: Context) {
        configure(uiView, with: nativeAd)
    }

    private func configure(_ adView: GoogleMobileAds.NativeAdView, with nativeAd: NativeAd) {
        (adView.headlineView as? UILabel)?.text = nativeAd.headline

        let bodyView = adView.bodyView as? UILabel
        bodyView?.text = nativeAd.body
        bodyView?.isHidden = nativeAd.body == nil

        let iconView = adView.iconView as? UIImageView
        iconView?.image = nativeAd.icon?.image
        iconView?.isHidden = nativeAd.icon?.image == nil

        let advertiserView = adView.advertiserView as? UILabel
        advertiserView?.text = nativeAd.advertiser
        advertiserView?.isHidden = nativeAd.advertiser == nil

        let mediaView = adView.mediaView
        mediaView?.mediaContent = nativeAd.mediaContent
        mediaView?.isHidden = nativeAd.mediaContent.aspectRatio <= 0

        if let callToActionView = adView.callToActionView as? UIButton {
            var configuration = callToActionView.configuration
            configuration?.title = nativeAd.callToAction
            callToActionView.configuration = configuration
            callToActionView.isHidden = nativeAd.callToAction == nil
        }

        // SDK needs this reference to register impressions, clicks, and the AdChoices overlay.
        adView.nativeAd = nativeAd
    }
}
