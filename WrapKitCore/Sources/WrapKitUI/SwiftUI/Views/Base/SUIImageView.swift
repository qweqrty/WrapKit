//
//  SUIImageView.swift
//  WrapKit
//
//  Created by Gulzat Zheenbek kyzy on 31/7/25.
//

import Foundation

#if canImport(SwiftUI)
import SwiftUI
import Kingfisher
import Combine

#if canImport(UIKit)
import UIKit
#endif

public struct SUIImageView: View {
    let viewWhileLoadingView: AnyView?
    let fallbackView: AnyView?
    let wrongUrlPlaceholderImage: Image?
    let backgroundColor: SwiftUIColor?
    let containerPresentation: SUIImageViewContainerPresentation

    @StateObject private var stateModel: SUIImageViewStateModel
    @State private var loadedImage: Image?
    @State private var shouldRenderTemplate = false
    @State private var isLoading = false
    @State private var hasError = false
    @State private var downloadTask: DownloadTask?
    @State private var activeRequestID = UUID()

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.displayScale) private var displayScale

    public init(
        adapter: ImageViewOutputSwiftUIAdapter,
        viewWhileLoadingView: AnyView? = nil,
        fallbackView: AnyView? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        backgroundColor: SwiftUIColor? = nil
    ) {
        _stateModel = .init(wrappedValue: .init(adapter: adapter))
        self.viewWhileLoadingView = viewWhileLoadingView
        self.fallbackView = fallbackView
        self.wrongUrlPlaceholderImage = wrongUrlPlaceholderImage
        self.backgroundColor = backgroundColor
        containerPresentation = .standard
    }

    init(
        adapter: ImageViewOutputSwiftUIAdapter,
        containerPresentation: SUIImageViewContainerPresentation
    ) {
        _stateModel = .init(wrappedValue: .init(adapter: adapter))
        viewWhileLoadingView = nil
        fallbackView = nil
        wrongUrlPlaceholderImage = nil
        backgroundColor = nil
        self.containerPresentation = containerPresentation
    }

    init(
        stateModel: SUIImageViewStateModel,
        viewWhileLoadingView: AnyView? = nil,
        fallbackView: AnyView? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        backgroundColor: SwiftUIColor? = nil
    ) {
        _stateModel = .init(wrappedValue: stateModel)
        self.viewWhileLoadingView = viewWhileLoadingView
        self.fallbackView = fallbackView
        self.wrongUrlPlaceholderImage = wrongUrlPlaceholderImage
        self.backgroundColor = backgroundColor
        containerPresentation = .standard
    }

    public var body: some View {
        Group {
            if stateModel.isHidden {
                SwiftUI.EmptyView()
            } else {
                ZStack {
                    if let symbolName {
                        systemSymbolView(named: symbolName)
                    } else if let loadedImage = loadedImage ?? cachedRemoteImage(for: colorScheme) {
                        contentView(loadedImage)
                    } else if hasError {
                        fallbackViewOrEmpty
                    }

                    if shouldShowLoadingView {
                        loadingView
                    }
                }
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .ifLet(backgroundColor) { $0.background($1) }
                .modifier(ImageViewContainerStyle(
                    model: model,
                    intrinsicSize: stateModel.intrinsicImageSize,
                    presentation: containerPresentation,
                    onPress: onPressAction,
                    onLongPress: onLongPressAction
                ))
                .modifier(FillWidthAspectRatio(widthByHeightRatio: fillWidthAspectRatio))
                .onChange(of: colorScheme) { newMode in
                    guard model.image?.isRemote == true else { return }
                    loadImage(for: newMode, completion: nil)
                }
            }
        }
        .onReceive(stateModel.$reloadToken) { _ in
            loadImage(for: colorScheme, completion: stateModel.takePendingCompletion())
        }
    }

    private var model: ImageViewPresentableModel {
        stateModel.model
    }

    private var fillWidthAspectRatio: CGFloat? {
        guard containerPresentation == .standard, model.stretchToContainerWidth == true else { return nil }
        if let heightByWidthRatio = model.heightByWidthRatio {
            return heightByWidthRatio > 0 ? 1 / heightByWidthRatio : nil
        }
        guard let size = (loadedImage ?? cachedRemoteImage(for: colorScheme))?.size,
              size.width > 0,
              size.height > 0 else { return nil }
        return size.width / size.height
    }

    private var onPressAction: (() -> Void)? {
        guard model.onPress != nil else { return nil }
        return { stateModel.performPress() }
    }

    private var onLongPressAction: (() -> Void)? {
        guard model.onLongPress != nil else { return nil }
        return { stateModel.performLongPress() }
    }

    private var symbolName: String? {
        guard case .symbolName(let name) = model.image else { return nil }
        return name
    }

    private var shouldShowLoadingView: Bool {
        if isLoading { return true }

        // Output updates can be delivered before SwiftUI executes the reload callback. UIKit
        // reveals its loading view synchronously for a valid remote URL, so derive that first
        // frame from the model as well instead of briefly rendering an empty image container.
        guard resolvedRemoteURL(for: colorScheme) != nil,
              loadedImage == nil,
              cachedRemoteImage(for: colorScheme) == nil,
              !hasError
        else { return false }
        return true
    }

    @ViewBuilder
    private var fallbackViewOrEmpty: some View {
        if let fallbackView {
            fallbackView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                #if !os(tvOS)
                .onTapGesture {
                    loadImage(for: colorScheme, completion: nil)
                }
                #endif
        } else {
            SwiftUI.EmptyView()
        }
    }

    @ViewBuilder
    private func systemSymbolView(named name: String) -> some View {
#if os(macOS)
        if #available(macOS 11.0, *) {
            systemSymbolContent(named: name)
        } else if let loadedImage {
            contentView(loadedImage)
        }
#else
        systemSymbolContent(named: name)
#endif
    }

    @available(macOS 11.0, *)
    private func systemSymbolContent(named name: String) -> some View {
        FittedSystemSymbol(
            name: name,
            contentModeIsFit: model.contentModeIsFit ?? true
        )
            .id(name)
            .foregroundColor(.accentColor)
    }

    @ViewBuilder
    private func contentView(_ image: Image) -> some View {
        #if canImport(UIKit) && !os(watchOS)
        if shouldRasterizeAsset {
            resizableContentView(SUIVectorImageRasterCache.shared.image(
                for: image,
                traits: UITraitCollection(traitsFrom: [
                    UITraitCollection.current,
                    UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light),
                    UITraitCollection(displayScale: displayScale)
                ])
            ))
        } else if shouldPrepareWrongURLPlaceholder, image.isSymbolImage {
            preparedWrongURLPlaceholder(image)
        } else {
            resizableContentView(image)
        }
        #else
        resizableContentView(image)
        #endif
    }

    private var shouldRasterizeAsset: Bool {
        guard case .asset = model.image else { return false }
        return true
    }

    private var shouldPrepareWrongURLPlaceholder: Bool {
        guard model.image?.isRemote == true else { return false }
        return resolvedRemoteURL(for: colorScheme) == nil
    }

    #if canImport(UIKit) && !os(watchOS)
    private func preparedWrongURLPlaceholder(_ image: Image) -> some View {
        GeometryReader { geometry in
            let preparedImage = SUIVectorImageRasterCache.shared.preparedImage(
                for: image,
                size: geometry.size,
                contentModeIsFit: model.contentModeIsFit ?? true
            )
            SwiftUIImage(image: preparedImage)
                .renderingMode(.template)
                .resizable()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .foregroundColor(SwiftUI.Color.accentColor)
        }
    }
    #endif

    @ViewBuilder
    private func resizableContentView(_ image: Image) -> some View {
        if shouldRenderTemplate {
            SwiftUIImage(image: image)
                .renderingMode(.template)
                .resizable()
                .modifier(OptionalAspectRatio(contentModeIsFit: resolvedContentModeIsFit))
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .center)
                .foregroundColor(SwiftUI.Color.accentColor)
        } else {
            SwiftUIImage(image: image)
                .resizable()
                .modifier(OptionalAspectRatio(contentModeIsFit: resolvedContentModeIsFit))
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .center)
        }
    }

    /// nil stretches the image. `CardView` creates its background image view with `.scaleToFill`, and `ImageView`
    /// changes the mode only when the model sets `contentModeIsFit`; other image views fit by default.
    private var resolvedContentModeIsFit: Bool? {
        if let contentModeIsFit = model.contentModeIsFit { return contentModeIsFit }
        return containerPresentation == .cardBackground ? nil : true
    }

    private var loadingView: some View {
        Group {
            if let viewWhileLoadingView {
                viewWhileLoadingView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                SwiftUI.EmptyView()
            }
        }
    }

    private func loadImage(for mode: ColorScheme, completion: ((Image?) -> Void)?) {
        let requestID = UUID()
        activeRequestID = requestID
        hasError = false

        switch model.image {
        case .asset(let image):
            downloadTask?.cancel()
            isLoading = false
            loadedImage = image
            shouldRenderTemplate = image?.rendersAsTemplateInImageView ?? false
            completion?(image)

        case .symbolName(let name):
            downloadTask?.cancel()
            isLoading = false
            let image = ImageFactory.systemImage(named: name)
            loadedImage = image
            shouldRenderTemplate = true
            completion?(image)

        case .data(let data):
            downloadTask?.cancel()
            isLoading = false
            shouldRenderTemplate = false
            guard let data, let image = Image(data: data) else {
                loadedImage = nil
                // UIKit only clears invalid data; fallback is reserved for a failed remote request.
                hasError = false
                completion?(nil)
                return
            }
            loadedImage = image
            completion?(image)

        case .url(let light, let dark):
            let url = mode == .dark ? dark : light
            loadImageFromURL(url, requestID: requestID, completion: completion)

        case .urlString(let light, let dark):
            let urlString = mode == .dark ? dark : light
            let url = urlString.flatMap(URL.init(string:))
            loadImageFromURL(url, requestID: requestID, completion: completion)

        case nil:
            downloadTask?.cancel()
            isLoading = false
            loadedImage = nil
            shouldRenderTemplate = false
            hasError = false
            completion?(nil)
        }
    }

    private func cachedRemoteImage(for mode: ColorScheme) -> Image? {
        guard let resolvedURL = resolvedRemoteURL(for: mode) else { return nil }
        return KingfisherManager.shared.cache.retrieveImageInMemoryCache(forKey: resolvedURL.absoluteString)
    }

    private func resolvedRemoteURL(for mode: ColorScheme) -> URL? {
        switch model.image {
        case .url(let light, let dark):
            return mode == .dark ? dark : light
        case .urlString(let light, let dark):
            let string = mode == .dark ? dark : light
            return string.flatMap(URL.init(string:))
        case .asset, .symbolName, .data, nil:
            return nil
        }
    }

    private func loadImageFromURL(
        _ url: URL?,
        requestID: UUID,
        completion: ((Image?) -> Void)?
    ) {
        guard let url else {
            downloadTask?.cancel()
            isLoading = false
            if let wrongUrlPlaceholderImage {
                loadedImage = wrongUrlPlaceholderImage
                shouldRenderTemplate = true
                hasError = false
                completion?(wrongUrlPlaceholderImage)
            } else {
                loadedImage = nil
                shouldRenderTemplate = false
                // A missing URL behaves like UIKit's nil placeholder and does not show fallback.
                hasError = false
                completion?(nil)
            }
            return
        }

        if let cachedImage = KingfisherManager.shared.cache.retrieveImageInMemoryCache(forKey: url.absoluteString) {
            loadedImage = cachedImage
            shouldRenderTemplate = false
            hasError = false
            isLoading = false
            completion?(cachedImage)
            return
        }

        if url != downloadTask?.sessionTask.originalURL {
            downloadTask?.cancel()
        }

        loadedImage = nil
        shouldRenderTemplate = false
        hasError = false
        isLoading = true

        KingfisherManager.shared.cache.retrieveImage(
            forKey: url.absoluteString,
            options: [.callbackQueue(.mainCurrentOrAsync)]
        ) { result in
            guard self.activeRequestID == requestID else { return }
            switch result {
            case .success(let cacheResult):
                DispatchQueue.main.async {
                    guard self.activeRequestID == requestID else { return }
                    self.loadedImage = cacheResult.image
                    self.shouldRenderTemplate = false
                    self.hasError = false
                    self.isLoading = false
                }
                downloadTask = KingfisherManager.shared.retrieveImage(
                    with: url,
                    options: [.callbackQueue(.mainCurrentOrAsync), .fromMemoryCacheOrRefresh],
                    completionHandler: { result in
                        DispatchQueue.main.async {
                            guard self.activeRequestID == requestID else { return }
                            self.downloadTask = nil
                            self.isLoading = false
                            switch result {
                            case .success(let value):
                                self.loadedImage = value.image
                                self.shouldRenderTemplate = false
                                self.hasError = false
                                completion?(value.image)
                            case .failure:
                                self.loadedImage = nil
                                self.shouldRenderTemplate = false
                                self.hasError = true
                                completion?(nil)
                            }
                        }
                    }
                )
            case .failure(let error):
                guard !error.isTaskCancelled else { return }
                downloadTask = KingfisherManager.shared.retrieveImage(
                    with: url,
                    options: [.callbackQueue(.mainCurrentOrAsync)],
                    completionHandler: { result in
                        DispatchQueue.main.async {
                            guard self.activeRequestID == requestID else { return }
                            self.downloadTask = nil
                            self.isLoading = false
                            switch result {
                            case .success(let value):
                                self.loadedImage = value.image
                                self.shouldRenderTemplate = false
                                self.hasError = false
                                completion?(value.image)
                            case .failure:
                                self.loadedImage = nil
                                self.shouldRenderTemplate = false
                                self.hasError = true
                                completion?(nil)
                            }
                        }
                    }
                )
            }
        }
    }
}

/// Keeps the native SF Symbol alignment canvas and scales that canvas into the available space.
/// `Image.resizable()` stretches the glyph bounds instead and loses the symbol's native margins.
@available(macOS 11.0, *)
private struct FittedSystemSymbol: View {
    private static let referenceFontSize: CGFloat = 17

    let name: String
    let contentModeIsFit: Bool

    var body: some View {
        GeometryReader { proxy in
            if let fontSize = fontSize(for: proxy.size) {
                symbol(fontSize: fontSize)
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
            }
        }
    }

    private func symbol(fontSize: CGFloat) -> some View {
        SwiftUIImage(systemName: name)
            .renderingMode(.template)
            .font(.system(size: fontSize))
            .imageScale(.medium)
            .fixedSize()
    }

    private func fontSize(for availableSize: CGSize) -> CGFloat? {
        guard let referenceSize = ImageFactory.systemImage(named: name)?.size,
              referenceSize.width > 0,
              referenceSize.height > 0,
              availableSize.width > 0,
              availableSize.height > 0
        else { return nil }

        let widthScale = availableSize.width / referenceSize.width
        let heightScale = availableSize.height / referenceSize.height
        let scale = contentModeIsFit
            ? min(widthScale, heightScale)
            : max(widthScale, heightScale)
        return Self.referenceFontSize * scale
    }
}

public struct SUIImageViewView: View {
    private let input: SUIImageViewInput

    @StateObject private var stateModel: SUIImageViewStateModel

    public init(model: ImageViewPresentableModel) {
        input = SUIImageViewInput(model: model)
        _stateModel = .init(wrappedValue: .init(model: model))
    }

    public var body: some View {
        SUIImageView(stateModel: stateModel)
            .onReceive(Just(input)) { newInput in
                stateModel.apply(
                    model: newInput.model,
                    inputRevision: newInput.revision
                )
            }
    }
}

private struct SUIImageViewInput {
    let revision = UUID()
    let model: ImageViewPresentableModel
}

// MARK: - Model Extensions
extension ImageViewPresentableModel {
    func mergingFullModel(_ model: ImageViewPresentableModel) -> ImageViewPresentableModel {
        let resolvedLayout: Layout? = {
            if let layout = model.layout {
                return layout
            }
            if case .asset(let image) = model.image {
                return (image?.size).map(Layout.fixed) ?? self.layout
            }
            if case .symbolName(let name) = model.image {
                return (ImageFactory.systemImage(named: name)?.size).map(Layout.fixed) ?? self.layout
            }
            return self.layout
        }()

        return ImageViewPresentableModel(
            accessibilityIdentifier: model.accessibilityIdentifier,
            accessibility: model.accessibility,
            layout: resolvedLayout,
            image: model.image,
            onPress: model.onPress,
            onLongPress: model.onLongPress,
            contentModeIsFit: model.contentModeIsFit ?? contentModeIsFit,
            contentInsets: model.contentInsets ?? contentInsets,
            borderWidth: model.borderWidth ?? borderWidth,
            borderColor: model.borderColor?.resolvedForImageLayer ?? borderColor,
            cornerRadius: model.cornerRadius ?? cornerRadius,
            alpha: model.alpha ?? alpha
        )
    }

    func clearingForNilModel() -> ImageViewPresentableModel {
        return ImageViewPresentableModel(
            accessibilityIdentifier: nil,
            accessibility: nil,
            layout: layout,
            image: nil,
            onPress: nil,
            onLongPress: nil,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }

    func replacingImage(_ image: ImageEnum?) -> ImageViewPresentableModel {
        replacing(image: image)
    }

    func replacingBorderColor(_ borderColor: Color?) -> ImageViewPresentableModel {
        replacing(borderColor: .some(borderColor?.resolvedForImageLayer))
    }

    func replacingOnPress(_ onPress: (() -> Void)?) -> ImageViewPresentableModel {
        replacing(onPress: onPress)
    }

    func replacingOnLongPress(_ onLongPress: (() -> Void)?) -> ImageViewPresentableModel {
        replacing(onLongPress: onLongPress)
    }

    private func replacing(
        image: ImageEnum?? = nil,
        onPress: (() -> Void)?? = nil,
        onLongPress: (() -> Void)?? = nil,
        borderColor: Color?? = nil
    ) -> ImageViewPresentableModel {
        return ImageViewPresentableModel(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            layout: layout,
            image: image ?? self.image,
            onPress: onPress ?? self.onPress,
            onLongPress: onLongPress ?? self.onLongPress,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor ?? self.borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }

    func updated(
        layout: ImageViewPresentableModel.Layout? = nil,
        image: ImageEnum? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) -> ImageViewPresentableModel {
        ImageViewPresentableModel(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            layout: layout ?? self.layout,
            image: image ?? self.image,
            onPress: onPress ?? self.onPress,
            onLongPress: onLongPress ?? self.onLongPress,
            contentModeIsFit: contentModeIsFit ?? self.contentModeIsFit,
            contentInsets: contentInsets ?? self.contentInsets,
            borderWidth: borderWidth ?? self.borderWidth,
            borderColor: borderColor ?? self.borderColor,
            cornerRadius: cornerRadius ?? self.cornerRadius,
            alpha: alpha ?? self.alpha
        )
    }
}

private extension Color {
    var resolvedForImageLayer: Color {
        #if canImport(UIKit) && !os(watchOS)
        // UIImageView stores `layer.borderColor` as a concrete CGColor when Output is called.
        // Resolve at the same boundary so a dynamic UIColor does not change later only in SwiftUI.
        return resolvedColor(with: UITraitCollection.current)
        #else
        return self
        #endif
    }
}

private extension ImageEnum {
    var isRemote: Bool {
        switch self {
        case .url, .urlString:
            return true
        case .asset, .symbolName, .data:
            return false
        }
    }
}

#if canImport(UIKit) && !os(watchOS)
private final class SUIVectorImageRasterCache {
    static let shared = SUIVectorImageRasterCache()

    private let images = NSCache<SUIAssetRasterKey, UIImage>()
    private let placeholderImages = NSCache<SUIPlaceholderRasterKey, UIImage>()
    private let maximumPixelDimension: CGFloat = 1_024

    private init() {
        images.countLimit = 16
        images.totalCostLimit = 32 * 1_024 * 1_024
        placeholderImages.countLimit = 16
        placeholderImages.totalCostLimit = 32 * 1_024 * 1_024
    }

    func image(for image: UIImage, traits: UITraitCollection) -> UIImage {
        // Do not replace animated/CI-backed images with a single raster frame.
        guard image.images == nil,
              image.imageAsset != nil || image.isSymbolImage,
              image.cgImage != nil || image.isSymbolImage else { return image }
        let key = SUIAssetRasterKey(image: image, traits: traits)
        if let cachedImage = images.object(forKey: key) {
            return cachedImage
        }

        let longestDimension = max(image.size.width, image.size.height)
        guard longestDimension > 0 else { return image }
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = image.isSymbolImage ? maximumPixelDimension / longestDimension : image.scale
        format.preferredRange = .extended
        let rasterizedImage = UIGraphicsImageRenderer(
            size: image.size,
            format: format
        ).image { context in
            traits.performAsCurrent {
                // SwiftUI can resolve a named UIImage through its original imageAsset,
                // discarding a baked withTintColor. UIImageView preserves that tint and
                // resolves dynamic catalog variants; UIImage.draw keeps the initially selected variant.
                if image.isSymbolImage {
                    image.draw(at: .zero)
                } else {
                    let imageView = UIImageView()
                    imageView.overrideUserInterfaceStyle = traits.userInterfaceStyle
                    if #available(iOS 17.0, tvOS 17.0, *) {
                        imageView.updateTraitsIfNeeded()
                    }
                    imageView.bounds = CGRect(origin: .zero, size: image.size)
                    imageView.contentMode = .scaleToFill
                    imageView.layer.contentsScale = format.scale
                    imageView.image = image
                    imageView.layoutIfNeeded()
                    imageView.layer.render(in: context.cgContext)
                }
            }
        }.withRenderingMode(image.renderingMode)
        let byteCount = rasterizedImage.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
        images.setObject(rasterizedImage, forKey: key, cost: byteCount)
        return rasterizedImage
    }

    func preparedImage(
        for image: UIImage,
        size: CGSize,
        contentModeIsFit: Bool
    ) -> UIImage {
        guard image.isSymbolImage, size.width > 0, size.height > 0 else { return image }
        // ImageEnum carries an unnamed UIImage, so preserve UIImageView's public SF Symbol
        // optical sizing in a raster canvas before handing the pixels back to SwiftUI.
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = UITraitCollection.current.displayScale
        format.preferredRange = .extended
        let cacheKey = SUIPlaceholderRasterKey(
            image: image,
            size: size,
            contentModeIsFit: contentModeIsFit,
            displayScale: format.scale
        )
        if let cachedImage = placeholderImages.object(forKey: cacheKey) {
            return cachedImage
        }
        let imageView = UIImageView(image: image)
        imageView.bounds = CGRect(origin: .zero, size: size)
        imageView.contentMode = contentModeIsFit ? .scaleAspectFit : .scaleAspectFill
        imageView.tintColor = .white
        imageView.layer.contentsScale = format.scale
        let rasterizedImage = UIGraphicsImageRenderer(
            size: size,
            format: format
        ).image { context in
            imageView.layer.render(in: context.cgContext)
        }.withRenderingMode(image.renderingMode)
        let pixelCount = Int(size.width * format.scale * size.height * format.scale)
        placeholderImages.setObject(rasterizedImage, forKey: cacheKey, cost: pixelCount * 4)
        return rasterizedImage
    }
}

private final class SUIAssetRasterKey: NSObject {
    let image: UIImage
    let traits: UITraitCollection

    init(image: UIImage, traits: UITraitCollection) {
        self.image = image
        self.traits = traits
    }

    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(ObjectIdentifier(image))
        hasher.combine(traits.hash)
        return hasher.finalize()
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let key = object as? SUIAssetRasterKey else { return false }
        return image === key.image && traits.isEqual(key.traits)
    }
}

private final class SUIPlaceholderRasterKey: NSObject {
    private let image: UIImage
    private let size: CGSize
    private let contentModeIsFit: Bool
    private let displayScale: CGFloat

    init(
        image: UIImage,
        size: CGSize,
        contentModeIsFit: Bool,
        displayScale: CGFloat
    ) {
        self.image = image
        self.size = size
        self.contentModeIsFit = contentModeIsFit
        self.displayScale = displayScale
    }

    override var hash: Int {
        var hasher = Hasher()
        hasher.combine(ObjectIdentifier(image))
        hasher.combine(size.width)
        hasher.combine(size.height)
        hasher.combine(contentModeIsFit)
        hasher.combine(displayScale)
        return hasher.finalize()
    }

    override func isEqual(_ object: Any?) -> Bool {
        guard let key = object as? SUIPlaceholderRasterKey else { return false }
        return image === key.image &&
            size == key.size &&
            contentModeIsFit == key.contentModeIsFit &&
            displayScale == key.displayScale
    }
}
#endif

// MARK: - View Modifiers
enum SUIImageViewContainerPresentation: Equatable {
    case standard
    case cardBackground
    case navigationHeader
}

private struct ImageViewContainerStyle: ViewModifier {
    let model: ImageViewPresentableModel?
    let intrinsicSize: CGSize?
    let presentation: SUIImageViewContainerPresentation
    let onPress: (() -> Void)?
    let onLongPress: (() -> Void)?
    
    private var effectiveOpacity: CGFloat {
        return model?.alpha ?? 1.0
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        let cornerRadius = model?.cornerRadius ?? 0
        if presentation == .cardBackground {
            styled(
                content,
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
            )
        } else if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
            styled(
                content,
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
        } else {
            styled(
                content,
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
            )
        }
    }

    private func styled<CornerShape: InsettableShape>(
        _ content: Content,
        shape: CornerShape
    ) -> some View {
        content
            .modifier(OptionalFrame(size: frameSize, idealSize: idealSize))
            .clipped()
            .clipShape(shape)
            .ifLet(border) { view, border in
                view.overlay {
                    if (model?.cornerRadius ?? 0) == 0, border.width >= 0 {
                        ImageViewSquareBorder(lineWidth: border.width).fill(
                            SwiftUIColor(border.color),
                            style: FillStyle(eoFill: true)
                        )
                    } else {
                        shape.strokeBorder(
                            SwiftUIColor(border.color),
                            lineWidth: border.width
                        )
                    }
                }
            }
            .modifier(ImageViewInteractionModifier(
                baseOpacity: effectiveOpacity,
                onPress: onPress,
                onLongPress: onLongPress
            ))
            .modifier(ImageViewAccessibilityModifier(
                model: model,
                onPress: onPress,
                onLongPress: onLongPress
            ))
    }

    private var frameSize: CGSize? {
        presentation == .standard ? model?.size : nil
    }

    private var idealSize: CGSize? {
        switch presentation {
        case .standard: intrinsicSize
        case .cardBackground: nil
        case .navigationHeader: model?.size ?? intrinsicSize
        }
    }

    private var border: (color: Color, width: CGFloat)? {
        guard let width = model?.borderWidth else { return nil }
        switch presentation {
        case .standard, .navigationHeader:
            return (model?.borderColor ?? .black, width)
        case .cardBackground:
            guard let color = model?.borderColor else { return nil }
            return (color, width)
        }
    }
}

// A filled ring keeps square inner corners exact without stroke-join coverage.
private struct ImageViewSquareBorder: Shape {
    var lineWidth: CGFloat

    var animatableData: CGFloat {
        get { lineWidth }
        set { lineWidth = newValue }
    }

    func path(in rect: CGRect) -> Path {
        guard lineWidth > 0 else { return Path() }
        return Path { path in
            path.addRect(rect)
            let innerRect = rect.insetBy(dx: lineWidth, dy: lineWidth)
            if innerRect.width > 0, innerRect.height > 0 {
                path.addRect(innerRect)
            }
        }
    }
}

private struct ImageViewInteractionModifier: ViewModifier {
    let baseOpacity: CGFloat
    let onPress: (() -> Void)?
    let onLongPress: (() -> Void)?

    @State private var isPressed = false

    private var hasInteraction: Bool {
        onPress != nil || onLongPress != nil
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if hasInteraction {
            interactive(content)
                .opacity(isPressed ? 0.5 : baseOpacity)
                .animation(
                    isPressed ? nil : .easeInOut(duration: 0.3),
                    value: isPressed
                )
        } else {
            content.opacity(baseOpacity)
        }
    }

    @ViewBuilder
    private func interactive(_ content: Content) -> some View {
        tappable(content)
            #if !os(tvOS)
            .onLongPressGesture(
                minimumDuration: 1,
                maximumDistance: 10,
                pressing: { isPressing in
                    isPressed = isPressing
                },
                perform: {
                    onLongPress?()
                }
            )
            #endif
    }

    @ViewBuilder
    private func tappable(_ content: Content) -> some View {
        #if !os(tvOS)
        if let onPress {
            content.onTapGesture(perform: onPress)
        } else {
            content
        }
        #else
        content
        #endif
    }
}

private struct ImageViewAccessibilityModifier: ViewModifier {
    let model: ImageViewPresentableModel?
    let onPress: (() -> Void)?
    let onLongPress: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        if onPress != nil || onLongPress != nil {
            content
                .accessibilityElement(children: .ignore)
                .accessibilityIdentifier(model?.accessibilityIdentifier ?? "")
                .accessibilityLabel(SwiftUI.Text(model?.accessibility?.label ?? ""))
                .accessibilityHint(SwiftUI.Text(model?.accessibility?.hint ?? ""))
                .accessibilityAddTraits([.isImage, .isButton])
                .modifier(ImageViewAccessibilityActionsModifier(
                    onPress: onPress,
                    onLongPress: onLongPress
                ))
        } else {
            content
                .accessibilityIdentifier(model?.accessibilityIdentifier ?? "")
                .accessibilityHidden(true)
        }
    }
}

private struct ImageViewAccessibilityActionsModifier: ViewModifier {
    let onPress: (() -> Void)?
    let onLongPress: (() -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        switch (onPress, onLongPress) {
        case let (onPress?, onLongPress?):
            content
                .accessibilityAction { onPress() }
                .accessibilityAction(named: SwiftUI.Text("Long press")) { onLongPress() }
        case let (onPress?, nil):
            content.accessibilityAction { onPress() }
        case let (nil, onLongPress?):
            content.accessibilityAction(named: SwiftUI.Text("Long press")) { onLongPress() }
        case (nil, nil):
            content
        }
    }
}

private struct OptionalFrame: ViewModifier {
    let size: CGSize?
    let idealSize: CGSize?

    func body(content: Content) -> some View {
        if let size = size {
            content.frame(width: size.width, height: size.height)
        } else {
            content.frame(
                minWidth: 0,
                idealWidth: idealSize?.width,
                maxWidth: .infinity,
                minHeight: 0,
                idealHeight: idealSize?.height,
                maxHeight: .infinity,
                alignment: .center
            )
        }
    }
}

private struct FillWidthAspectRatio: ViewModifier {
    let widthByHeightRatio: CGFloat?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let widthByHeightRatio {
            content
                .aspectRatio(widthByHeightRatio, contentMode: .fit)
                .frame(maxWidth: .infinity)
        } else {
            content
        }
    }
}

private struct OptionalAspectRatio: ViewModifier {
    /// nil keeps the resizable image stretched, like `UIView.ContentMode.scaleToFill`.
    let contentModeIsFit: Bool?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let contentModeIsFit {
            content.aspectRatio(contentMode: contentModeIsFit ? .fit : .fill)
        } else {
            content
        }
    }
}

private struct CircularSwiftUIProgressView: View {
    @State private var isAnimating = false

    private let lineWidth: CGFloat = 2
    private let size: CGFloat = 18

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.28)
            .stroke(
                SwiftUIColor.secondary,
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            )
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(.linear(duration: 0.9).repeatForever(autoreverses: false), value: isAnimating)
            .onAppear {
                isAnimating = true
            }
    }
}

#endif
