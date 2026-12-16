//
//  Button.swift
//  WrapKit
//
//  Created by Stas Lee on 5/8/23.
//

import Foundation

public struct ButtonStyle: HashableWithReflection {
    public static let defaultCornerRadius: CGFloat = 12
    
    public let backgroundColor: Color?
    public let backgroundStyle: ColorStyle?
    public let titleColor: Color?
    public let imageTintColor: Color?
    public let borderWidth: CGFloat
    public let borderColor: Color?
    public let pressedColor: Color?
    public let pressedTintColor: Color?
    public let disabledTextColor: Color?
    public let disabledBackgroundColor: Color?
    public let font: Font?
    public let cornerStyle: CornerStyle
    public let wrongUrlPlaceholderImage: Image?
    public let loadingIndicatorColor: Color?
    public let glassConfiguration: GlassConfiguration?
    
    public init(
        backgroundColor: Color? = nil,
        titleColor: Color? = nil,
        imageTintColor: Color? = nil,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil,
        pressedColor: Color? = nil,
        pressedTintColor: Color? = nil,
        disabledTextColor: Color? = nil,
        disabledBackgroundColor: Color? = nil,
        font: Font? = nil,
        cornerRadius: CGFloat,
        glassConfiguration: GlassConfiguration? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        loadingIndicatorColor: Color? = nil
    ) {
        self.init(
            backgroundColor: backgroundColor,
            titleColor: titleColor,
            imageTintColor: imageTintColor,
            borderWidth: borderWidth,
            borderColor: borderColor,
            pressedColor: pressedColor,
            pressedTintColor: pressedTintColor,
            disabledTextColor: disabledTextColor,
            disabledBackgroundColor: disabledBackgroundColor,
            font: font,
            cornerStyle: .fixed(cornerRadius),
            glassConfiguration: glassConfiguration,
            wrongUrlPlaceholderImage: wrongUrlPlaceholderImage,
            loadingIndicatorColor: loadingIndicatorColor
        )
    }

    public init(
        backgroundColor: ColorStyle,
        titleColor: Color? = nil,
        imageTintColor: Color? = nil,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil,
        pressedColor: Color? = nil,
        pressedTintColor: Color? = nil,
        disabledTextColor: Color? = nil,
        disabledBackgroundColor: Color? = nil,
        font: Font? = nil,
        cornerRadius: CGFloat,
        glassConfiguration: GlassConfiguration? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        loadingIndicatorColor: Color? = nil
    ) {
        self.init(
            backgroundColor: backgroundColor,
            titleColor: titleColor,
            imageTintColor: imageTintColor,
            borderWidth: borderWidth,
            borderColor: borderColor,
            pressedColor: pressedColor,
            pressedTintColor: pressedTintColor,
            disabledTextColor: disabledTextColor,
            disabledBackgroundColor: disabledBackgroundColor,
            font: font,
            cornerStyle: .fixed(cornerRadius),
            glassConfiguration: glassConfiguration,
            wrongUrlPlaceholderImage: wrongUrlPlaceholderImage,
            loadingIndicatorColor: loadingIndicatorColor
        )
    }
    
    public init(
        backgroundColor: Color? = nil,
        titleColor: Color? = nil,
        imageTintColor: Color? = nil,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil,
        pressedColor: Color? = nil,
        pressedTintColor: Color? = nil,
        disabledTextColor: Color? = nil,
        disabledBackgroundColor: Color? = nil,
        font: Font? = nil,
        cornerStyle: CornerStyle = isAvailableOS26 && isLiquidGlassEnabled ? .automatic : .fixed(ButtonStyle.defaultCornerRadius),
        glassConfiguration: GlassConfiguration? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        loadingIndicatorColor: Color? = nil
    ) {
        self.init(
            legacyBackgroundColor: backgroundColor,
            backgroundStyle: backgroundColor.map(ColorStyle.solid),
            titleColor: titleColor,
            imageTintColor: imageTintColor,
            borderWidth: borderWidth,
            borderColor: borderColor,
            pressedColor: pressedColor,
            pressedTintColor: pressedTintColor,
            disabledTextColor: disabledTextColor,
            disabledBackgroundColor: disabledBackgroundColor,
            font: font,
            cornerStyle: cornerStyle,
            glassConfiguration: glassConfiguration,
            wrongUrlPlaceholderImage: wrongUrlPlaceholderImage,
            loadingIndicatorColor: loadingIndicatorColor
        )
    }

    public init(
        backgroundColor: ColorStyle,
        titleColor: Color? = nil,
        imageTintColor: Color? = nil,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil,
        pressedColor: Color? = nil,
        pressedTintColor: Color? = nil,
        disabledTextColor: Color? = nil,
        disabledBackgroundColor: Color? = nil,
        font: Font? = nil,
        cornerStyle: CornerStyle = isAvailableOS26 && isLiquidGlassEnabled ? .automatic : .fixed(ButtonStyle.defaultCornerRadius),
        glassConfiguration: GlassConfiguration? = nil,
        wrongUrlPlaceholderImage: Image? = nil,
        loadingIndicatorColor: Color? = nil
    ) {
        let legacyBackgroundColor: Color? = switch backgroundColor {
        case .solid(let color): color
        case .gradient: nil
        }
        self.init(
            legacyBackgroundColor: legacyBackgroundColor,
            backgroundStyle: backgroundColor,
            titleColor: titleColor,
            imageTintColor: imageTintColor,
            borderWidth: borderWidth,
            borderColor: borderColor,
            pressedColor: pressedColor,
            pressedTintColor: pressedTintColor,
            disabledTextColor: disabledTextColor,
            disabledBackgroundColor: disabledBackgroundColor,
            font: font,
            cornerStyle: cornerStyle,
            glassConfiguration: glassConfiguration,
            wrongUrlPlaceholderImage: wrongUrlPlaceholderImage,
            loadingIndicatorColor: loadingIndicatorColor
        )
    }

    private init(
        legacyBackgroundColor: Color?,
        backgroundStyle: ColorStyle?,
        titleColor: Color?,
        imageTintColor: Color?,
        borderWidth: CGFloat,
        borderColor: Color?,
        pressedColor: Color?,
        pressedTintColor: Color?,
        disabledTextColor: Color?,
        disabledBackgroundColor: Color?,
        font: Font?,
        cornerStyle: CornerStyle,
        glassConfiguration: GlassConfiguration?,
        wrongUrlPlaceholderImage: Image?,
        loadingIndicatorColor: Color?
    ) {
        self.backgroundColor = legacyBackgroundColor
        self.backgroundStyle = backgroundStyle
        self.titleColor = titleColor
        self.imageTintColor = imageTintColor
        self.borderColor = borderColor
        self.pressedColor = pressedColor
        self.pressedTintColor = pressedTintColor
        self.disabledTextColor = disabledTextColor ?? titleColor?.withAlphaComponent(0.5)
        self.disabledBackgroundColor = disabledBackgroundColor ?? legacyBackgroundColor?.withAlphaComponent(0.5)
        self.font = font
        self.borderWidth = borderWidth
        self.cornerStyle = cornerStyle
        self.glassConfiguration = glassConfiguration
        self.wrongUrlPlaceholderImage = wrongUrlPlaceholderImage
        self.loadingIndicatorColor = loadingIndicatorColor
    }
    
    public enum GlassConfiguration: HashableWithReflection {
        /// Creates a configuration for a button that has a Liquid Glass style.
        case glass
        /// Creates a configuration for a button that has a prominent Liquid Glass style.
        case prominentGlass
        /// Creates a configuration for a button that has a clear Liquid Glass style.
        case clearGlass
        /// Creates a configuration for a button that has a prominent, clear Liquid Glass style.
        case prominentClearGlass
    }
}

public protocol ButtonOutput: HiddableOutput {
    func display(model: ButtonPresentableModel?)
    func display(enabled: Bool)
    func display(image: Image?)
    func display(contentInset: EdgeInsets)
    func display(style: ButtonStyle?)
    func display(title: String?)
    func display(spacing: CGFloat)
    func display(onPress: (() -> Void)?)
    func display(height: CGFloat)
    func display(isHidden: Bool)
}

public extension ButtonOutput {
    func display(contentInset: EdgeInsets) {}
}

public struct ButtonPresentableModel {
    public let accessibilityIdentifier: String?
    public let accessibility: Accessibility?
    public let height: CGFloat?
    public let width: CGFloat?
    public let title: String?
    public let image: Image?
    public let spacing: CGFloat?
    public let contentInset: EdgeInsets?
    public let isGlassEffectEnabled: Bool?
    public let onPress: (() -> Void)?
    public let style: ButtonStyle?
    public let enabled: Bool?
    
    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        title: String? = nil,
        image: Image? = nil,
        spacing: CGFloat? = nil,
        contentInset: EdgeInsets? = nil,
        isGlassEffectEnabled: Bool? = nil,
        height: CGFloat? = nil,
        width: CGFloat? = nil,
        style: ButtonStyle? = nil,
        enabled: Bool? = nil,
        onPress: (() -> Void)? = nil
    ) {
        self.accessibilityIdentifier = accessibilityIdentifier
        self.accessibility = accessibility
        self.spacing = spacing
        self.contentInset = contentInset
        self.isGlassEffectEnabled = isGlassEffectEnabled
        self.image = image
        self.onPress = onPress
        self.title = title
        self.height = height
        self.width = width
        self.style = style
        self.enabled = enabled
    }
}

#if canImport(UIKit)
import UIKit

extension Button: ButtonOutput {
    public func display(model: ButtonPresentableModel?) {
        isHidden = model == nil
        accessibilityIdentifier = model?.accessibilityIdentifier
        accessibilityLabel = model?.accessibility?.label
        accessibilityHint = model?.accessibility?.hint
        display(style: model?.style) // need to be first
        if let spacing = model?.spacing { display(spacing: spacing) }
        if let contentInset = model?.contentInset { display(contentInset: contentInset) }
        display(title: model?.title)
        display(image: model?.image)
        if let height = model?.height { display(height: height) }
        if let enabled = model?.enabled { updateAppearance(enabled: enabled) }
        // MARK: Apply accessibility AFTER all properties are set
        display(onPress: model?.onPress)
    }
    
    public func display(image: Image?) {
        setImage(image, for: .normal)

        if #available(iOS 15.0, *) {
            if var config = configuration {
                config.image = image
                applyConfiguration(config)
            }
        }
        applyImageTintColor(configuredImageTintColor)
    }

    public func display(contentInset: EdgeInsets) {
        self.contentInset = contentInset.asUIEdgeInsets
    }
    
    public func display(enabled: Bool) {
        updateAppearance(enabled: enabled)
    }
    
    public func display(height: CGFloat) {
        if let anchoredConstraints = anchoredConstraints {
            anchoredConstraints.height?.constant = height
        } else {
            anchoredConstraints = anchor(.height(height))
        }
    }
    
    public func display(style: ButtonStyle?) {
        guard let style else { return }

        configuredImageTintColor = style.imageTintColor
        applyImageTintColor(style.imageTintColor)
        textColor = style.titleColor ?? .white
        textBackgroundColor = style.backgroundStyle?.solidColor
        normalBackgroundStyle = style.backgroundStyle
        self.pressedTextColor = style.pressedTintColor
        self.disabledTextColor = style.disabledTextColor ?? textColor?.withAlphaComponent(0.5)
        self.disabledBackgroundColor = style.disabledBackgroundColor
        self.pressedBackgroundColor = style.pressedColor
        self.wrongUrlPlaceholderImage = style.wrongUrlPlaceholderImage
        self.loadingIndicatorColor = style.loadingIndicatorColor
        displayGlass(style: style)
    }

    private func displayGlass(style: ButtonStyle) {
        guard let glassConfiguration = style.glassConfiguration else {
            resetGlassConfigurationIfNeeded()
            if let textColor = style.titleColor { self.setTitleColor(textColor, for: .normal) }
            if let titleLabelFont = style.font { self.titleLabel?.font = titleLabelFont }
            self.layer.borderColor = style.borderColor?.cgColor
            self.layer.borderWidth = style.borderWidth
            applyButtonCornerStyle(style.cornerStyle)
            applyBackgroundStyle(style.backgroundStyle)
            applyStateBackground()
            return
        }
        
        let previousConfiguration = configuration
        if #available(iOS 26, macOS 26, watchOS 26, tvOS 26, *), isLiquidGlassEnabled {
            self.activeGlassConfiguration = glassConfiguration
            var config: UIButton.Configuration = switch glassConfiguration {
            case .glass: .glass()
            case .clearGlass: .clearGlass()
            case .prominentGlass: .prominentGlass()
            case .prominentClearGlass: .prominentClearGlass()
            }
            let usesProminentGlass = glassConfiguration == .prominentGlass || glassConfiguration == .prominentClearGlass
            let nativeBackgroundColor = config.background.backgroundColor
            config.background.strokeColor = style.borderColor
            config.background.strokeWidth = style.borderWidth
            
            applyConfigurationBackgroundColor(textBackgroundColor, to: &config)
            config.baseForegroundColor = textColor ?? .white
            if let imageTintColor = style.imageTintColor {
                config.imageColorTransformer = UIConfigurationColorTransformer { _ in
                    imageTintColor
                }
            }
            if let previousConfiguration {
                if let attributedTitle = previousConfiguration.attributedTitle {
                    config.attributedTitle = attributedTitle
                } else {
                    config.title = previousConfiguration.title
                }
                config.image = previousConfiguration.image
            } else {
                config.title = title(for: .normal) ?? titleLabel?.text
                config.image = image(for: .normal) ?? imageView?.image
            }
            if let font = style.font {
                config.titleTextAttributesTransformer = .init { [weak self] container in
                    var updated = container
                    updated.font = font
                    // Prominent glass gets its title color in configurationUpdateHandler.
                    if !usesProminentGlass {
                        let isEnabled = self?.isEnabled ?? true
                        updated.foregroundColor = (isEnabled ? self?.textColor : self?.disabledTextColor) ?? .white
                    }
                    return updated
                }
            }
            config.titleLineBreakMode = .byTruncatingTail
            config.titleAlignment = switch contentHorizontalAlignment {
                case .center, .fill: .center
                case .leading, .left: .leading
                case .trailing, .right: .trailing
                @unknown default: .center
            }

            config.background.cornerRadius = style.cornerStyle.value ?? ButtonStyle.defaultCornerRadius
            if case .automatic = style.cornerStyle {
                config.cornerStyle = .capsule
                // A previous style may have clipped the native capsule's rim and shadow.
                layer.masksToBounds = false
            } else {
                config.cornerStyle = .fixed
                applyCornerStyle(style.cornerStyle)
            }

            var isPreviouslyHighlighted = false
            configurationUpdateHandler = { [weak self] button in
                guard let self = self, var updated = button.configuration else { return }

                if button.isHighlighted && button.isEnabled {
                    isPreviouslyHighlighted = true
                    self.applyConfigurationBackgroundColor(pressedBackgroundColor ?? textBackgroundColor, to: &updated)
                    let baseForegroundColor = pressedTextColor ?? textColor ?? button.currentTitleColor
                    updated.baseForegroundColor = baseForegroundColor
                    updated.imageColorTransformer = .init { _ in baseForegroundColor }
                    UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 6, options: .allowUserInteraction) { [unowned self] in
                        self.pressAnimations.forEach {
                            switch $0 {
                            case .shrink:
                                button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                            }
                        }
                    }
                } else {
                    let stateBackgroundColor = button.isEnabled ? self.textBackgroundColor : (self.disabledBackgroundColor ?? self.textBackgroundColor)
                    if isPreviouslyHighlighted {
                        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 6, options: .allowUserInteraction) { [unowned self] in
                            self.applyConfigurationBackgroundColor(stateBackgroundColor, to: &updated)
                            updated.baseForegroundColor = self.textColor
                            updated.imageColorTransformer = self.configuredImageTintColor.map { imageTintColor in
                                UIConfigurationColorTransformer { _ in imageTintColor }
                            }
                            button.transform = .identity
                        }
                    } else {
                        self.applyConfigurationBackgroundColor(stateBackgroundColor, to: &updated)
                        updated.baseForegroundColor = self.textColor
                        updated.imageColorTransformer = self.configuredImageTintColor.map { imageTintColor in
                            UIConfigurationColorTransformer { _ in imageTintColor }
                        }
                        button.transform = .identity
                    }
                    isPreviouslyHighlighted = false
                }

                if usesProminentGlass {
                    if button.isEnabled {
                        updated.background.backgroundColor = nativeBackgroundColor
                    } else {
                        // UIKit desaturates the prominent tint when disabled. Draw the disabled color as a fill over untinted glass.
                        updated.baseBackgroundColor = .clear
                        updated.background.backgroundColor = self.disabledBackgroundColor ?? self.textBackgroundColor ?? nativeBackgroundColor
                    }

                    // Prominent glass blends a single-color title into the material. A second color object
                    // with the same value on the first character makes UIKit draw the title as is.
                    if let color = button.isEnabled ? updated.baseForegroundColor : self.disabledTextColor,
                       var title = updated.attributedTitle ?? updated.title.map({ AttributedString($0) }),
                       !title.characters.isEmpty {
                        title.uiKit.foregroundColor = color
                        let first = title.startIndex..<title.index(afterCharacter: title.startIndex)
                        title[first].uiKit.foregroundColor = UIColor { color.resolvedColor(with: $0) }
                        updated.attributedTitle = title
                    }
                }
                button.configuration = updated
            }

            applyConfiguration(config)
            self.backgroundColor = .clear
            updateSpacings()
        }

        if let textColor = style.titleColor { self.setTitleColor(textColor, for: .normal) }
        if let titleLabelFont = style.font { self.titleLabel?.font = titleLabelFont }

        if #available(iOS 15.0, *), configuration != nil {
            // borders + cornerRadius applied through configuration.background above
        } else {
            self.layer.borderColor = style.borderColor?.cgColor
            self.layer.borderWidth = style.borderWidth
            applyButtonCornerStyle(style.cornerStyle)
            applyStateBackground()
        }
    }

    public func display(title: String?) {
        self.setTitle(title?.removingPercentEncoding ?? title, for: .normal)
    }
    
    func displayTitleWithoutAnimation(_ title: String?) {
        let resolvedTitle = title?.removingPercentEncoding ?? title
        guard self.title(for: .normal) != resolvedTitle else { return }

        UIView.performWithoutAnimation {
            self.setTitle(resolvedTitle, for: .normal)
            self.layoutIfNeeded()
        }
        applyInteractivityAndAccessibility()
    }

    public func display(spacing: CGFloat) {
        self.spacing = spacing
    }
    
    public func display(onPress: (() -> Void)?) {
        self.onPress = onPress
        applyInteractivityAndAccessibility()
    }
    
    public func display(isHidden: Bool) {
        self.isHidden = isHidden
    }
}

extension Button: LoadingOutput {
    public func display(isLoading: Bool) {
        self.isLoading = isLoading
        titleLabel?.alpha = isLoading ? 0 : 1
        imageView?.alpha = isLoading ? 0 : 1
        let loader = CommonLoadingiOSAdapter.NVActivityLoader(
            onView: self,
            loadingViewColor: loadingIndicatorColor ?? .red,
            wrapperViewColor: .clear
        )
        
        loader.display(isLoading: isLoading)
    }
}

public enum PressAnimation: HashableWithReflection {
    case shrink
}

open class Button: UIButton {
    private static let backgroundGradientLayerName = "ButtonBackgroundGradientLayer"

    private struct ImageTintAppearance {
        let normalImage: UIImage?
        let highlightedImage: UIImage?
        let selectedImage: UIImage?
        let disabledImage: UIImage?
        let normalSymbolConfiguration: UIImage.SymbolConfiguration?
        let highlightedSymbolConfiguration: UIImage.SymbolConfiguration?
        let selectedSymbolConfiguration: UIImage.SymbolConfiguration?
        let disabledSymbolConfiguration: UIImage.SymbolConfiguration?
        let tintColor: UIColor?
        let imageViewTintColor: UIColor?
        let hadConfiguration: Bool
        let configurationImage: UIImage?
        let configurationImageColorTransform: ((UIColor) -> UIColor)?
        let configurationSymbolConfiguration: UIImage.SymbolConfiguration?
    }

    var currentAnimator: UIViewPropertyAnimator?
    public var currentImageEnum: ImageEnum?
    
    public var onPress: (() -> Void)? {
        didSet {
            removeTarget(self, action: #selector(onTap), for: .touchUpInside)
            guard onPress != nil else { return }
            addTarget(self, action: #selector(onTap), for: .touchUpInside)
        }
    }
    
    public var spacing: CGFloat = 0 {
        didSet { updateSpacings() }
    }
    
    public var contentInset: UIEdgeInsets = .zero {
        didSet { updateSpacings() }
    }

    private var activeGlassConfiguration: ButtonStyle.GlassConfiguration?

    private var hasCustomContentInset: Bool {
        return contentInset.top != .zero
            || contentInset.left != .zero
            || contentInset.bottom != .zero
            || contentInset.right != .zero
    }

    public var textColor: UIColor? {
        didSet {
            setTitleColor(textColor, for: .normal)
        }
    }
    public var textBackgroundColor: UIColor? {
        didSet {
            if #available(iOS 15.0, *), var configuration {
                applyConfigurationBackgroundColor(textBackgroundColor, to: &configuration)
                applyConfiguration(configuration)
                if !isEnabled, activeGlassConfiguration != nil { setNeedsUpdateConfiguration() }
            } else {
                backgroundColor = textBackgroundColor
            }
        }
    }
    
    open override func setImage(_ image: UIImage?, for state: UIControl.State) {
        if let configuredImageTintColor, imageTintAppearance != nil {
            restoreImageTintAppearance()
            setImageWithoutApplyingStyleTint(image, for: state)
            applyImageTintColor(configuredImageTintColor)
            return
        }

        setImageWithoutApplyingStyleTint(image, for: state)
    }

    private func setImageWithoutApplyingStyleTint(_ image: UIImage?, for state: UIControl.State) {
        super.setImage(image, for: state)

        if #available(iOS 15.0, *), var configuration {
            if imageTintAppearance != nil {
                configuration.image = tintedImageForCurrentState()
                applyConfiguration(configuration)
            } else if state == .normal || state == imageStateForCurrentControlState {
                configuration.image = image
                applyConfiguration(configuration)
            }
        }
    }

    @available(iOS 15.0, *)
    open override func updateConfiguration() {
        super.updateConfiguration()
        guard imageTintAppearance != nil, var configuration else { return }
        configuration.image = tintedImageForCurrentState()
        self.configuration = configuration
    }

    open override func setTitle(_ title: String?, for state: UIControl.State) {
        if #available(iOS 15.0, *), var configuration {
            if activeGlassConfiguration != nil, title == nil {
                // UIKit otherwise restores the legacy title during a configuration update.
                super.setTitle(nil, for: state)
            }
            var attrs = AttributeContainer()
            attrs.font = titleLabel?.font
            attrs.foregroundColor = textColor
            configuration.attributedTitle = title ??= { .init($0, attributes: attrs) }
            applyConfiguration(configuration)
            if activeGlassConfiguration != nil { setNeedsUpdateConfiguration() }
        } else {
            super.setTitle(title, for: state)
        }
    }

    open override func setTitleColor(_ color: UIColor?, for state: UIControl.State) {
        if #available(iOS 15.0, *), var configuration {
            configuration.baseForegroundColor = color
            applyConfiguration(configuration)
            if activeGlassConfiguration != nil { setNeedsUpdateConfiguration() }
        } else {
            super.setTitleColor(color, for: state)
        }
    }
    
    open override var contentHorizontalAlignment: UIControl.ContentHorizontalAlignment {
        didSet {
            if #available(iOS 15.0, *), var configuration {
                configuration.titleAlignment = switch contentHorizontalAlignment {
                case .center, .fill: .center
                case .leading, .left: .leading
                case .trailing, .right: .trailing
                @unknown default: .center
                }
                applyConfiguration(configuration)
            } else {
                super.contentHorizontalAlignment = contentHorizontalAlignment
            }
        }
    }
    
    public var isLoading: Bool?
    public var loadingIndicatorColor: UIColor?
    public var pressedTextColor: UIColor?
    /// Title color for the disabled state; replaces dimming the title label.
    public var disabledTextColor: UIColor? {
        didSet {
            super.setTitleColor(disabledTextColor, for: .disabled)
            if #available(iOS 15.0, *), activeGlassConfiguration != nil { setNeedsUpdateConfiguration() }
        }
    }
    public var disabledBackgroundColor: UIColor? {
        didSet { applyStateBackground() }
    }
    public var pressedBackgroundColor: UIColor?
    public var pressAnimations = Set<PressAnimation>()
    public var wrongUrlPlaceholderImage: UIImage?
    open var anchoredConstraints: AnchoredConstraints?
    public var normalBackgroundStyle: ColorStyle?
    private var configuredImageTintColor: UIColor?
    private var imageTintAppearance: ImageTintAppearance?

    private var backgroundGradientLayer: CAGradientLayer? {
        layer.sublayers?
            .first(where: { $0.name == Self.backgroundGradientLayerName }) as? CAGradientLayer
    }
    
    private func updateSpacings() {
        if #available(iOS 15.0, *), var configuration {
//            if #available(iOS 26, *), usesLiquidGlassConfiguration, !hasCustomContentInset {
//                configuration.imagePadding = spacing
//                self.configuration = configuration
//                return
//            }

            configuration.contentInsets = .init(
                top: contentInset.top,
                leading: contentInset.left,
                bottom: contentInset.bottom,
                trailing: contentInset.right
            )
            configuration.imagePadding = spacing
            applyConfiguration(configuration)
            return
        }
        let isRTL = UIView.userInterfaceLayoutDirection(for: self.semanticContentAttribute) == .rightToLeft
        if isRTL {
            contentEdgeInsets = .init(top: contentInset.top, left: contentInset.left + spacing * 2, bottom: contentInset.bottom, right: contentInset.right)
            titleEdgeInsets = .init(top: 0, left: -spacing, bottom: 0, right: spacing)
        } else {
            contentEdgeInsets = .init(top: contentInset.top, left: contentInset.left, bottom: contentInset.bottom, right: contentInset.right + spacing * 2)
            titleEdgeInsets = .init(top: 0, left: spacing, bottom: 0, right: -spacing)
        }
    }
    
    open override var semanticContentAttribute: UISemanticContentAttribute {
        didSet {
            updateSpacings()
        }
    }

    open override func layoutSubviews() {
        super.layoutSubviews()
        backgroundGradientLayer?.frame = bounds
    }

    public convenience init(
        style: ButtonStyle,
        title: String? = nil,
        enabled: Bool = true
    ) {
        self.init(
            textColor: style.titleColor ?? .white,
            backgroundColor: style.backgroundStyle?.solidColor ?? .clear,
            pressedTextColor: style.pressedTintColor,
            pressedBackgroundColor: style.pressedColor
        )
        
        display(style: style)
        setTitle(title, for: .normal)
        isEnabled = enabled
        updateAppearance(enabled: enabled)
        applyInteractivityAndAccessibility()
    }
    
    public convenience init(
        image: UIImage? = nil,
        tintColor: UIColor? = nil,
        textColor: UIColor? =  isAvailableOS26 ? nil : .white, // MYO-7040 fix Timer text flashing
        titleLabelFont: UIFont? = nil,
        backgroundColor: UIColor = .clear,
        pressedTextColor: UIColor? = nil,
        pressedBackgroundColor: UIColor? = nil,
        contentInset: UIEdgeInsets = .zero,
        spacing: CGFloat = 0,
        contentHorizontalAlignment: UIControl.ContentHorizontalAlignment = .center,
        isHidden: Bool = false,
        isEnabled: Bool = true,
        lineBreakingMode: NSLineBreakMode = .byTruncatingTail,
        type: UIButton.ButtonType = isAvailableOS26 ? .system : .custom // MYO-7040 fix Timer text flashing
    ) {
        self.init(type: type)
        if let tintColor = tintColor { self.tintColor = tintColor }
        if let image = image { setImage(image, for: .normal) }
        if let textColor = textColor { self.setTitleColor(textColor, for: .normal) }
        if let titleLabelFont = titleLabelFont { self.titleLabel?.font = titleLabelFont }
        self.textColor = textColor
        self.textBackgroundColor = backgroundColor
        self.contentHorizontalAlignment = contentHorizontalAlignment
        self.titleLabel?.lineBreakMode = lineBreakingMode
        self.isEnabled = isEnabled
        self.spacing = spacing
        self.contentInset = contentInset
        self.isHidden = isHidden
        self.pressedTextColor = pressedTextColor
        self.pressedBackgroundColor = pressedBackgroundColor
        updateSpacings()
        
        display(style: .init(
            backgroundColor: .solid(backgroundColor),
            titleColor: textColor,
            pressedColor: pressedBackgroundColor,
            pressedTintColor: pressedTextColor,
            font: titleLabelFont
        ))
    }
    
    open override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        
        switch currentImageEnum {
        case .url, .urlString:
            setImage(currentImageEnum, completion: nil)
        default:
            break
        }
    }
    
    @objc private func onTap() {
        onPress?()
    }
    
    open override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let hasTargetActions = allTargets.contains { target in
            actions(forTarget: target, forControlEvent: .touchUpInside) != nil
        }
        if #available(iOS 14.0, *) {
            let hasMenu = menu != nil
            if !hasMenu && !hasTargetActions {
                return false
            }
            return super.point(inside: point, with: event)
        } else if !hasTargetActions {
            return false
        }
        return super.point(inside: point, with: event)
    }
    
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if #available(iOS 15.0, *), configuration != nil {
            super.touchesBegan(touches, with: event)
            return
        }
        layoutIfNeeded()

        let applyPressedState: () -> Void = { [weak self] in
            guard let self else { return }
            self.pressAnimations.forEach {
                switch $0 {
                case .shrink:
                    self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                }
            }
            if let pressedBackgroundColor = self.pressedBackgroundColor {
                self.removeBackgroundGradient()
                self.textBackgroundColor = pressedBackgroundColor
                self.backgroundColor = pressedBackgroundColor
            } else {
                self.applyBackgroundStyle(self.normalBackgroundStyle)
            }

            self.setTitleColor(self.pressedTextColor ?? self.textColor, for: .normal)
        }

        if pressAnimations.contains(.shrink) {
            UIView.animate(
                withDuration: 0.24,
                delay: 0,
                usingSpringWithDamping: 0.65,
                initialSpringVelocity: 3,
                options: .allowUserInteraction,
                animations: applyPressedState
            )
        } else {
            UIView.animate(
                withDuration: 0.12,
                delay: 0,
                options: [.allowUserInteraction, .curveEaseOut],
                animations: applyPressedState
            )
        }
        super.touchesBegan(touches, with: event)
    }
    
    open override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        if #available(iOS 15.0, *), configuration != nil {
            super.touchesCancelled(touches, with: event)
            return
        }
        self.transform = CGAffineTransform(scaleX: 1, y: 1)
        self.applyBackgroundStyle(normalBackgroundStyle)
        self.setTitleColor(textColor, for: .normal)
        
        super.touchesCancelled(touches, with: event)
    }
    
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if #available(iOS 15.0, *), configuration != nil {
            super.touchesEnded(touches, with: event)
            return
        }

        let restoreState: () -> Void = { [weak self] in
            self?.transform = CGAffineTransform(scaleX: 1, y: 1)
            self?.applyBackgroundStyle(self?.normalBackgroundStyle)
            self?.setTitleColor(self?.textColor, for: .normal)
        }

        if pressAnimations.contains(.shrink) {
            UIView.animate(
                withDuration: 0.24,
                delay: 0,
                usingSpringWithDamping: 0.75,
                initialSpringVelocity: 2,
                options: .allowUserInteraction,
                animations: restoreState
            )
        } else {
            UIView.animate(
                withDuration: 0.12,
                delay: 0,
                options: [.allowUserInteraction, .curveEaseInOut],
                animations: restoreState
            )
        }
        super.touchesEnded(touches, with: event)
    }
    
    open func updateAppearance(enabled: Bool) {
        isEnabled = enabled
        applyStateBackground()
    }
    
    open override func accessibilityActivate() -> Bool {
        if let onPress {
            // Respect enabled state for VO.
            // If "disabled", don't activate.
            let enabledForA11y = isEnabled && !isHidden
            guard enabledForA11y else { return false }

            onPress()
            return true
        }
        return super.accessibilityActivate()
    }

    /// Shows disabledBackgroundColor while disabled; glass buttons get it from configurationUpdateHandler.
    private func applyStateBackground() {
        if #available(iOS 15.0, *), configuration != nil {
            if activeGlassConfiguration != nil { setNeedsUpdateConfiguration() }
            return
        }
        guard normalBackgroundStyle != nil else { return }
        if !isEnabled, let disabledBackgroundColor {
            removeBackgroundGradient()
            backgroundColor = disabledBackgroundColor
            return
        }
        applyBackgroundStyle(normalBackgroundStyle)
        // A gradient has no single color to derive a disabled color from.
        backgroundGradientLayer?.opacity = isEnabled ? 1 : 0.5
    }

    private func applyBackgroundStyle(_ style: ColorStyle?) {
        switch style {
        case .solid(let color):
            removeBackgroundGradient()
            textBackgroundColor = color
            backgroundColor = color
        case .gradient(let gradient):
            let colors = gradient.colors
            guard !colors.isEmpty else {
                removeBackgroundGradient()
                textBackgroundColor = .clear
                backgroundColor = .clear
                return
            }
            textBackgroundColor = .clear
            backgroundColor = .clear
            applyBackgroundGradient(
                colors: colors,
                startPoint: gradient.startPoint,
                endPoint: gradient.endPoint
            )
        case .none:
            removeBackgroundGradient()
            textBackgroundColor = .clear
            backgroundColor = .clear
        }
    }

    private func applyBackgroundGradient(
        colors: [Color],
        startPoint: CGPoint,
        endPoint: CGPoint
    ) {
        let gradientLayer = backgroundGradientLayer ?? CAGradientLayer()
        gradientLayer.name = Self.backgroundGradientLayerName
        gradientLayer.colors = colors.map(\.cgColor)
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = layer.cornerRadius

        if gradientLayer.superlayer == nil {
            layer.insertSublayer(gradientLayer, at: 0)
        }
    }

    private func removeBackgroundGradient() {
        backgroundGradientLayer?.removeFromSuperlayer()
    }
}

private extension Button {
    @available(iOS 15.0, *)
    func applyConfiguration(_ configuration: UIButton.Configuration) {
        guard activeGlassConfiguration != nil else {
            self.configuration = configuration
            return
        }
        UIView.performWithoutAnimation {
            self.configuration = configuration
            layoutIfNeeded()
        }
    }

    func applyImageTintColor(_ imageTintColor: UIColor?) {
        guard let imageTintColor else {
            restoreImageTintAppearance()
            return
        }

        captureImageTintAppearanceIfNeeded()
        if let font = titleLabel?.font {
            let configuration = UIImage.SymbolConfiguration(pointSize: font.pointSize, weight: .regular)
            setPreferredSymbolConfiguration(configuration, forImageIn: .normal)
            setPreferredSymbolConfiguration(configuration, forImageIn: .highlighted)
            setPreferredSymbolConfiguration(configuration, forImageIn: .selected)
            setPreferredSymbolConfiguration(configuration, forImageIn: .disabled)
        }

        guard let imageTintAppearance else { return }
        let normalImage = (imageTintAppearance.normalImage ?? imageTintAppearance.configurationImage)?
            .withRenderingMode(.alwaysTemplate)
        let highlightedImage = (imageTintAppearance.highlightedImage ?? normalImage)?
            .withRenderingMode(.alwaysTemplate)
        let selectedImage = (imageTintAppearance.selectedImage ?? normalImage)?
            .withRenderingMode(.alwaysTemplate)
        let disabledImage = (imageTintAppearance.disabledImage ?? normalImage)?
            .withRenderingMode(.alwaysTemplate)

        super.setImage(normalImage, for: .normal)
        super.setImage(highlightedImage, for: .highlighted)
        super.setImage(selectedImage, for: .selected)
        super.setImage(disabledImage, for: .disabled)

        if #available(iOS 15.0, *), var configuration {
            configuration.image = tintedImageForCurrentState()
            configuration.imageColorTransformer = UIConfigurationColorTransformer { _ in
                imageTintColor
            }
            self.configuration = configuration
        }

        tintColor = imageTintColor
        imageView?.tintColor = imageTintColor
        setNeedsLayout()
    }

    func captureImageTintAppearanceIfNeeded() {
        guard imageTintAppearance == nil else { return }

        let hadConfiguration: Bool
        let configurationImage: UIImage?
        let configurationImageColorTransform: ((UIColor) -> UIColor)?
        let configurationSymbolConfiguration: UIImage.SymbolConfiguration?
        if #available(iOS 15.0, *), let configuration {
            hadConfiguration = true
            configurationImage = configuration.image
            configurationImageColorTransform = configuration.imageColorTransformer?.transform
            configurationSymbolConfiguration = configuration.preferredSymbolConfigurationForImage
        } else {
            hadConfiguration = false
            configurationImage = nil
            configurationImageColorTransform = nil
            configurationSymbolConfiguration = nil
        }

        imageTintAppearance = .init(
            normalImage: image(for: .normal),
            highlightedImage: image(for: .highlighted),
            selectedImage: image(for: .selected),
            disabledImage: image(for: .disabled),
            normalSymbolConfiguration: preferredSymbolConfigurationForImage(in: .normal),
            highlightedSymbolConfiguration: preferredSymbolConfigurationForImage(in: .highlighted),
            selectedSymbolConfiguration: preferredSymbolConfigurationForImage(in: .selected),
            disabledSymbolConfiguration: preferredSymbolConfigurationForImage(in: .disabled),
            tintColor: tintColor,
            imageViewTintColor: imageView?.tintColor,
            hadConfiguration: hadConfiguration,
            configurationImage: configurationImage,
            configurationImageColorTransform: configurationImageColorTransform,
            configurationSymbolConfiguration: configurationSymbolConfiguration
        )
    }

    var imageStateForCurrentControlState: UIControl.State {
        if !isEnabled { return .disabled }
        if isHighlighted { return .highlighted }
        if isSelected { return .selected }
        return .normal
    }

    func tintedImageForCurrentState() -> UIImage? {
        image(for: imageStateForCurrentControlState) ?? image(for: .normal)
    }

    func restoreImageTintAppearance() {
        guard let imageTintAppearance else { return }

        // Restore the underlying state images even while a configuration is
        // active. They become visible again if a later style removes that
        // configuration (for example, when leaving Liquid Glass).
        super.setImage(imageTintAppearance.normalImage, for: .normal)
        super.setImage(imageTintAppearance.highlightedImage, for: .highlighted)
        super.setImage(imageTintAppearance.selectedImage, for: .selected)
        super.setImage(imageTintAppearance.disabledImage, for: .disabled)

        if #available(iOS 15.0, *), var configuration {
            configuration.image = imageTintAppearance.hadConfiguration
                ? imageTintAppearance.configurationImage
                : imageTintAppearance.normalImage
            configuration.imageColorTransformer = imageTintAppearance.configurationImageColorTransform.map {
                UIConfigurationColorTransformer($0)
            }
            configuration.preferredSymbolConfigurationForImage = imageTintAppearance.hadConfiguration
                ? imageTintAppearance.configurationSymbolConfiguration
                : imageTintAppearance.normalSymbolConfiguration
            self.configuration = configuration
        }

        setPreferredSymbolConfiguration(imageTintAppearance.normalSymbolConfiguration, forImageIn: .normal)
        setPreferredSymbolConfiguration(imageTintAppearance.highlightedSymbolConfiguration, forImageIn: .highlighted)
        setPreferredSymbolConfiguration(imageTintAppearance.selectedSymbolConfiguration, forImageIn: .selected)
        setPreferredSymbolConfiguration(imageTintAppearance.disabledSymbolConfiguration, forImageIn: .disabled)
        tintColor = imageTintAppearance.tintColor
        imageView?.tintColor = imageTintAppearance.imageViewTintColor
        self.imageTintAppearance = nil
        setNeedsLayout()
    }

    @available(iOS 15.0, *)
    func applyConfigurationBackgroundColor(_ color: UIColor?, to configuration: inout UIButton.Configuration) {
        switch activeGlassConfiguration {
        case .prominentGlass?, .prominentClearGlass?:
            // Tint the native material instead of replacing it with a solid fill.
            configuration.baseBackgroundColor = color
        default:
            // Preserve existing fills for ordinary glass and non-glass configurations.
            configuration.background.backgroundColor = color
        }
    }

    func resetGlassConfigurationIfNeeded() {
        guard activeGlassConfiguration != nil else { return }
        configurationUpdateHandler = nil
        if #available(iOS 15.0, *) {
            configuration = nil
        }
        activeGlassConfiguration = nil
    }
    
    func applyButtonCornerStyle(_ cornerStyle: CornerStyle) {
        switch cornerStyle {
        case .automatic:
            layer.maskedCorners = .allCorners
            layer.cornerRadius = min(bounds.height, bounds.width) / 2
            layer.masksToBounds = true
        case .fixed(let radius):
            layer.maskedCorners = .allCorners
            layer.cornerRadius = radius
            layer.masksToBounds = false
        case .none:
            layer.maskedCorners = []
            layer.cornerRadius = .zero
            layer.masksToBounds = false
        case .corners(let corners):
            layer.maskedCorners = corners.maskedCorners
            layer.cornerRadius = corners.maximum
            layer.masksToBounds = corners.maximum > .zero
        }
    }
}

private extension ColorStyle {
    var solidColor: Color? {
        switch self {
        case .solid(let color):
            return color
        case .gradient:
            return nil
        }
    }
}

// MARK: Accessibility
private extension Button {
    func applyInteractivityAndAccessibility() {
        let enabledForA11y = isEnabled && !isHidden

        isAccessibilityElement = true

        var traits: UIAccessibilityTraits = []
        if onPress != nil {
            traits.insert(.button)
        } else {
            traits.insert(.staticText)
        }
        if !enabledForA11y {
            traits.insert(.notEnabled)
        }
        accessibilityTraits = traits

        let titleText = title(for: .normal)?.trimmingCharacters(in: .newlines)
        if let t = titleText, !t.isEmpty {
            accessibilityLabel = t
        } else {
            accessibilityLabel = nil
        }

        accessibilityHint = nil
    }
}

//@available(iOS 17.0, *)
//#Preview {
//    Button(style: .init(), title: "Example")
//}

#endif
