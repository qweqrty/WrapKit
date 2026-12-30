//
//  ImageView.swift
//  WrapKit
//
//  Created by Stas Lee on 5/8/23.
//

import Foundation

public protocol ImageViewOutput: HiddableOutput {
    func display(model: ImageViewPresentableModel?, completion: ((Image?) -> Void)?)
    func display(image: ImageEnum?, completion: ((Image?) -> Void)?)
    func display(size: CGSize?)
    func display(onPress: (() -> Void)?)
    func display(onLongPress: (() -> Void)?)
    func display(contentModeIsFit: Bool)
    func display(borderWidth: CGFloat?)
    func display(borderColor: Color?)
    func display(cornerRadius: CGFloat?)
    func display(alpha: CGFloat?)
    func display(isHidden: Bool)
}

public extension ImageViewOutput {
    // sourcery: skipSpy
    func display(model: ImageViewPresentableModel?) {
        display(model: model, completion: nil)
    }
    // sourcery: skipSpy
    func display(image: ImageEnum?) {
        display(image: image, completion: nil)
    }
}

public struct ImageViewPresentableModel: HashableWithReflection {
    public enum Layout: HashableWithReflection {
        case fixed(CGSize)
        case fillWidth(heightByWidthRatio: CGFloat?)
    }

    public let accessibility: Accessibility?
    public let layout: Layout?
    public let image: ImageEnum?
    public let onPress: (() -> Void)?
    public let onLongPress: (() -> Void)?
    public let contentModeIsFit: Bool?
    public let contentInsets: EdgeInsets?
    public let borderWidth: CGFloat?
    public let borderColor: Color?
    public let cornerRadius: CGFloat?
    public let alpha: CGFloat?
    public let accessibilityIdentifier: String?

    public var size: CGSize? {
        guard case let .fixed(size) = layout else { return nil }
        return size
    }

    public var stretchToContainerWidth: Bool? {
        guard case .fillWidth = layout else { return nil }
        return true
    }

    public var heightByWidthRatio: CGFloat? {
        guard case let .fillWidth(heightByWidthRatio) = layout else { return nil }
        return heightByWidthRatio
    }

    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        layout: Layout? = nil,
        image: ImageEnum? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) {
        self.accessibilityIdentifier = accessibilityIdentifier
        self.accessibility = accessibility
        self.layout = layout
        self.image = image
        self.onPress = onPress
        self.onLongPress = onLongPress
        self.contentModeIsFit = contentModeIsFit
        self.contentInsets = contentInsets
        self.borderWidth = borderWidth
        self.borderColor = borderColor
        self.cornerRadius = cornerRadius
        self.alpha = alpha
    }

    /// Convenience for the semantic `ImageEnum.symbolName` source.
    public static func systemSymbol(
        _ name: String,
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        size: CGSize? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) -> Self {
        .init(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            size: size,
            image: .symbolName(name),
            onPress: onPress,
            onLongPress: onLongPress,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }

    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        size: CGSize?,
        image: ImageEnum? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) {
        self.init(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            layout: size.map(Layout.fixed),
            image: image,
            onPress: onPress,
            onLongPress: onLongPress,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }

    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        image: ImageEnum? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        stretchToContainerWidth: Bool,
        heightByWidthRatio: CGFloat? = nil,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) {
        let layout: Layout? = stretchToContainerWidth || heightByWidthRatio != nil
            ? .fillWidth(heightByWidthRatio: heightByWidthRatio)
            : nil
        self.init(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            layout: layout,
            image: image,
            onPress: onPress,
            onLongPress: onLongPress,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }

    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        image: ImageEnum? = nil,
        onPress: (() -> Void)? = nil,
        onLongPress: (() -> Void)? = nil,
        contentModeIsFit: Bool? = nil,
        heightByWidthRatio: CGFloat,
        contentInsets: EdgeInsets? = nil,
        borderWidth: CGFloat? = nil,
        borderColor: Color? = nil,
        cornerRadius: CGFloat? = nil,
        alpha: CGFloat? = nil
    ) {
        self.init(
            accessibilityIdentifier: accessibilityIdentifier,
            accessibility: accessibility,
            layout: .fillWidth(heightByWidthRatio: heightByWidthRatio),
            image: image,
            onPress: onPress,
            onLongPress: onLongPress,
            contentModeIsFit: contentModeIsFit,
            contentInsets: contentInsets,
            borderWidth: borderWidth,
            borderColor: borderColor,
            cornerRadius: cornerRadius,
            alpha: alpha
        )
    }
}

#if canImport(UIKit) && !os(watchOS)
import UIKit
import Kingfisher

public extension ImageView {
    func setImage(
        _ image: ImageEnum?,
        animation: UIView.AnimationOptions = .transitionCrossDissolve,
        closure: ((Image?) -> Void)? = nil
    ) {
        if Thread.isMainThread {
            handleImage(image, closure: closure)
         } else {
             DispatchQueue.main.async { [weak self] in
                 self?.handleImage(image, closure: closure)
             }
         }
    }

    private func handleImage(_ image: ImageEnum?, kingfisherOptions: KingfisherOptionsInfo = [], closure: ((Image?) -> Void)? = nil) {
        currentImageEnum = image

        switch image {
        case .asset(let image):
            cancelDownloadTask()
            self.animatedSet(image)
            closure?(image)
        case .symbolName(let name):
            cancelDownloadTask()
            let image = ImageFactory.systemImage(named: name)
            self.animatedSet(image)
            closure?(image)
        case .url(let lightUrl, let darkUrl):
            let url = traitCollection.userInterfaceStyle == .dark ? darkUrl : lightUrl
            self.loadImage(url, kingfisherOptions: kingfisherOptions, closure: closure)
        case .urlString(let lightString, let darkString):
            let string = traitCollection.userInterfaceStyle == .dark ? darkString : lightString
            let url = URL(string: string ?? "")
            self.loadImage(url, kingfisherOptions: kingfisherOptions, closure: closure)
        case .data(let data):
            cancelDownloadTask()
            guard let data else {
                clearCurrentImage()
                closure?(nil)
                return
            }
            let image = UIImage(data: data)
            self.animatedSet(image)
            closure?(image)
        case nil:
            clearCurrentImage()
            viewWhileLoadingView?.isHidden = true
            fallbackView?.isHidden = true
            closure?(nil)
        }
    }

    private func loadImage(
        _ url: URL?,
        kingfisherOptions: KingfisherOptionsInfo,
        closure: ((Image?) -> Void)? = nil
    ) {
        guard let url else {
            cancelDownloadTask()
            animatedSet(wrongUrlPlaceholderImage, completion: closure)
            return
        }
        if url != downloadTask?.sessionTask.originalURL {
            cancelDownloadTask()
        }
        fallbackView?.isHidden = true
        viewWhileLoadingView?.isHidden = false

        KingfisherManager.shared.cache.retrieveImage(
            forKey: url.absoluteString,
            options: [.callbackQueue(.mainCurrentOrAsync)]
        ) { [weak self] result in
            guard let self else { return }
            guard self.isCurrentImageURL(url) else { return }

            switch result {
            case .success(let image):
                self.animatedSet(image.image)
                downloadTask = retrieveImage(
                    url: url,
                    kingfisherOptions: [.callbackQueue(.mainCurrentOrAsync), .fromMemoryCacheOrRefresh] + kingfisherOptions,
                    completion: closure
                )
            case .failure(let error):
                guard !error.isTaskCancelled else { return }
                downloadTask = retrieveImage(
                    url: url,
                    kingfisherOptions: [.callbackQueue(.mainCurrentOrAsync)] + kingfisherOptions,
                    completion: closure
                )
            }
        }
    }

    private func isCurrentImageURL(_ url: URL) -> Bool {
        switch currentImageEnum {
        case .url(let lightUrl, let darkUrl):
            let currentUrl = traitCollection.userInterfaceStyle == .dark ? darkUrl : lightUrl
            return currentUrl == url
        case .urlString(let lightString, let darkString):
            let currentString = traitCollection.userInterfaceStyle == .dark ? darkString : lightString
            return URL(string: currentString ?? "") == url
        case .asset, .symbolName, .data, nil:
            return false
        }
    }

    private func retrieveImage(
        url: URL,
        kingfisherOptions: KingfisherOptionsInfo,
        completion: ((Image?) -> Void)? = nil
    ) -> DownloadTask? {
        return KingfisherManager.shared.retrieveImage(
            with: url,
            options: [.callbackQueue(.mainCurrentOrAsync), .fromMemoryCacheOrRefresh] + kingfisherOptions
        ) { [weak self] result in
            guard let self = self else { return }
            downloadTask = nil
            switch result {
            case .success(let image):
                self.animatedSet(image.image, completion: completion)
            case .failure(let error):
                guard !error.isTaskCancelled else { return }
                self.animatedSet(nil)
                self.showFallbackView(url)
                completion?(nil)
            }
        }
    }

    private func showFallbackView(_ url: URL, kingfisherOptions: KingfisherOptionsInfo = []) {
        viewWhileLoadingView?.isHidden = true
        viewWhileLoadingView?.alpha = 0
        guard let fallbackView else { return }
        fallbackView.isHidden = false
        fallbackView.animations.insert(.shrink)
        fallbackView.onPress = { [weak self] in
            self?.viewWhileLoadingView?.alpha = 1
            self?.loadImage(url, kingfisherOptions: kingfisherOptions)
        }
    }

    private func animatedSet(_ image: UIImage?, completion: ((Image?) -> Void)? = nil) {
        cancelCurrentAnimation()
        currentAnimator = UIViewPropertyAnimator(duration: 0.3, curve: .easeInOut) { [weak self] in
            self?.image = image
        }
        currentAnimator?.addCompletion { [weak self] _ in
            self?.currentAnimator = nil
            self?.viewWhileLoadingView?.isHidden = true
            completion?(image)
        }

        // Start the animation
        currentAnimator?.startAnimation()
    }
}

open class ImageView: UIImageView {
    public var currentAnimator: UIViewPropertyAnimator?
    public var currentImageEnum: ImageEnum?
    internal var downloadTask: DownloadTask?
    private var restingAlpha: CGFloat = 1

    open override var image: UIImage? {
        get {
            super.image
        }
        set {
            if newValue == nil {
                clearCurrentImage()
            } else {
                super.image = newValue
            }
        }
    }

    open var anchoredConstraints: AnchoredConstraints?

    public func cancelCurrentAnimation() {
        currentAnimator?.stopAnimation(true) // Stop the animation and leave the view in its current state
        currentAnimator = nil
    }

    fileprivate func cancelDownloadTask() {
        downloadTask?.cancel()
        downloadTask = nil
    }

    fileprivate func clearCurrentImage() {
        cancelDownloadTask()
        cancelCurrentAnimation()
        super.image = nil
    }

    public var onPress: (() -> Void)? {
        didSet {
            removeGestureRecognizer(tapGestureRecognizer)
            guard onPress != nil else { return }
            addGestureRecognizer(tapGestureRecognizer)
        }
    }

    public var onLongPress: (() -> Void)? {
        didSet {
            removeGestureRecognizer(longPressRecognizer)
            guard onLongPress != nil else { return }
            addGestureRecognizer(longPressRecognizer)
        }
    }

    lazy var tapGestureRecognizer: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(didTap))
        recognizer.numberOfTapsRequired = 1
        return recognizer
    }()

    lazy var longPressRecognizer: UILongPressGestureRecognizer = {
        let recognizer = UILongPressGestureRecognizer(target: self, action: #selector(didLongPress))
        recognizer.minimumPressDuration = 1
        return recognizer
    }()

    public override var tintColor: UIColor! {
        didSet {
            if let image = self.image {
                if #available(iOS 13.0, *) {
                    if case .symbolName = currentImageEnum {
                        super.image = image.withRenderingMode(.alwaysTemplate)
                    } else {
                        self.setImage(.asset(image.withTintColor(tintColor)))
                    }
                }
                super.tintColor = tintColor
            }
        }
    }

    public var viewWhileLoadingView: ViewUIKit? {
        didSet {
            viewWhileLoadingView?.removeFromSuperview()
            guard let viewWhileLoadingView else { return }
            addSubview(viewWhileLoadingView)
            viewWhileLoadingView.fillSuperview()
            viewWhileLoadingView.isHidden = true
        }
    }
    public var fallbackView: ViewUIKit? {
        didSet {
            fallbackView?.removeFromSuperview()
            guard let fallbackView else { return }
            addSubview(fallbackView)
            fallbackView.fillSuperview()
            fallbackView.isHidden = true
        }
    }

    public var wrongUrlPlaceholderImage: UIImage?

    open override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        switch currentImageEnum {
        case .url(let lightUrl, let darkUrl): // changed
            if lightUrl == darkUrl {
                return
            }
            setImage(currentImageEnum)
        case .urlString(let light, let dark): // changed
            if light == dark {
                return
            }
            setImage(currentImageEnum)
        case .symbolName:
            setImage(currentImageEnum)
        case .asset, .data:
            if #available(iOS 13.0, *), let image = self.image, image.renderingMode == .alwaysTemplate {
                setImage(.asset(self.image?.withTintColor(tintColor)))
            }
        case .none:
            break
        }
    }

    public init(
        image: UIImage? = nil,
        contentMode: UIImageView.ContentMode = .scaleAspectFit,
        cornerRadius: CGFloat = 0,
        borderColor: UIColor = .clear,
        borderWidth: CGFloat = 0,
        tintColor: UIColor? = nil,
        isHidden: Bool = false
    ) {
        super.init(image: image)
        self.isHidden = isHidden
        self.contentMode = contentMode
        if let tintColor = tintColor {
            self.tintColor = tintColor
        }
        self.cornerRadius = cornerRadius
        self.isUserInteractionEnabled = true
        self.clipsToBounds = true
    }

    public override init(frame: CGRect) {
        super.init(frame: .zero)
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func didTap() {
        onPress?()
    }

    @objc private func didLongPress(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            onLongPress?()
        }
    }

    override open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        layoutIfNeeded()
        super.touchesBegan(touches, with: event)
        guard onLongPress != nil || onPress != nil else { return }
        restingAlpha = alpha
        self.alpha = 0.5
    }

    override open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 6, options: .allowUserInteraction) { [weak self] in
            self?.transform = CGAffineTransform(scaleX: 1, y: 1)
        }
        super.touchesEnded(touches, with: event)
        guard onLongPress != nil || onPress != nil else { return }

        UIView.animate(withDuration: 0.3, delay: 0, options: [.allowUserInteraction]) { [weak self] in
            guard let self else { return }
            alpha = restingAlpha
        }
    }

    override open func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 6, options: .allowUserInteraction) { [weak self] in
            self?.transform = CGAffineTransform(scaleX: 1, y: 1)
        }
        super.touchesCancelled(touches, with: event)
        guard onLongPress != nil || onPress != nil else { return }

        UIView.animate(withDuration: 0.3, delay: 0, options: [.allowUserInteraction]) { [weak self] in
            guard let self else { return }
            alpha = restingAlpha
        }
    }
}

extension ImageView: ImageViewOutput {
    public func display(model: ImageViewPresentableModel?, completion: ((Image?) -> Void)? = nil) {
        isHidden = model == nil
        display(onPress: model?.onPress)
        display(onLongPress: model?.onLongPress)
        self.accessibilityLabel = model?.accessibility?.label
        self.accessibilityHint = model?.accessibility?.hint
        self.accessibilityIdentifier = model?.accessibilityIdentifier
        hideShimmer()
        display(image: model?.image, completion: completion)
        if let size = model?.size {
            display(size: size)
        }

        switch model?.image {
        case .asset(let image) where model?.size == nil:
            display(size: image?.size)
        case .symbolName(let name) where model?.size == nil:
            display(size: ImageFactory.systemImage(named: name)?.size)
        default:
            break
        }
        if let contentModeIsFit = model?.contentModeIsFit { display(contentModeIsFit: contentModeIsFit) }

        if let borderColor = model?.borderColor {
            display(borderColor: borderColor)
        }
        if let borderWidth = model?.borderWidth {
            display(borderWidth: borderWidth)
        }

        if let cornerRadius = model?.cornerRadius {
            display(cornerRadius: cornerRadius)
        }
        if let alpha = model?.alpha {
            display(alpha: alpha)
        }
    }

    public func display(size: CGSize?) {
        if let size = size {
            if let anchoredConstraints = anchoredConstraints {
                    anchoredConstraints.height?.constant = size.height
                    anchoredConstraints.width?.constant = size.width
            } else {
                anchoredConstraints = anchor(
                    .height(size.height, priority: .required),
                    .width(size.width, priority: .required)
                )
            }
        }
    }

    public func display(borderColor: UIColor?) {
        self.layer.borderColor = borderColor?.cgColor
    }

    public func display(borderWidth: CGFloat?) {
        guard let borderWidth else { return }
        self.layer.borderWidth = borderWidth
    }

    public func display(cornerRadius: CGFloat?) {
        guard let cornerRadius else { return }
        self.cornerRadius = cornerRadius
        self.layer.cornerRadius = cornerRadius
    }

    public func display(image: ImageEnum?, completion: ((Image?) -> Void)?) {
        self.setImage(image, closure: completion)
    }

    public func display(onPress: (() -> Void)?) {
        self.onPress = onPress
        applyInteractivityAndAccessibility()
    }

    public func display(onLongPress: (() -> Void)?) {
        self.onLongPress = onLongPress
        applyInteractivityAndAccessibility()
    }

    public func display(contentModeIsFit: Bool) {
        self.contentMode = contentModeIsFit == true ? .scaleAspectFit : .scaleAspectFill
    }

    public func display(alpha: CGFloat?) {
        guard let alpha else { return }
        restingAlpha = alpha
        self.alpha = alpha
    }

    public func display(isHidden: Bool) {
        self.isHidden = isHidden
    }
}

// MARK: - Accessibility
private extension ImageView {
    func applyInteractivityAndAccessibility() {
        let hasTap = (onPress != nil)
        let hasLong = (onLongPress != nil)
        let interactive = hasTap || hasLong

        isAccessibilityElement = interactive
        accessibilityTraits = interactive ? [.image, .button] : []

        var actions: [UIAccessibilityCustomAction] = []

        if let onLongPress {
            actions.append(UIAccessibilityCustomAction(name: "Long press", actionHandler: { _ in
                onLongPress()
                return true
            }))
        }

        accessibilityCustomActions = actions.isEmpty ? nil : actions
    }
    open override func accessibilityActivate() -> Bool {
        guard let onPress else { return super.accessibilityActivate() }
        onPress()
        return true
    }
}
#endif
