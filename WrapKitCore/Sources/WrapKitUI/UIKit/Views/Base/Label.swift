//
//  Label.swift
//  WrapKit
//
//  Created by Stas Lee on 5/8/23.
//

import Foundation

public enum LabelAnimationStyle {
    case none
    case circle(lineColor: Color)
}

public protocol TextOutput: HiddableOutput {
    func display(model: TextOutputPresentableModel?)
    func display(textModel: TextOutputPresentableModel.TextModel?)
    func display(text: String?)
    func display(attributes: [TextAttributes])
    func display(htmlString: String?, config: HTMLAttributedStringConfig?)
    func display(id: String?, from startAmount: Decimal, to endAmount: Decimal, mapToString: ((Decimal) -> TextOutputPresentableModel.TextModel)?, animationStyle: LabelAnimationStyle, duration: TimeInterval, completion: (() -> Void)?)
    func display(isHidden: Bool)
}
extension TextOutput {
    // sourcery: skipSpy
    func display(htmlString: String?) {
        self.display(htmlString: htmlString, config: .default)
    }
}
public struct TextOutputPresentableModel: HashableWithReflection {
    public indirect enum TextModel: HashableWithReflection {
        case text(String?)
        case attributes([TextAttributes])
        case attributedString(String?, config: HTMLAttributedStringConfig?)
        case animatedDecimal(
            id: String? = nil,
            from: Decimal,
            to: Decimal,
            mapToString: ((Decimal) -> TextModel)?,
            animationStyle: LabelAnimationStyle,
            duration: TimeInterval,
            completion: (() -> Void)?
        )
        @available(*, deprecated, message: "Animated double is going to be deprecated. Use animatedDecimal instead")
        case animated(
            id: String? = nil,
            Double,
            Double,
            mapToString: ((Double) -> TextModel)?,
            animationStyle: LabelAnimationStyle,
            duration: TimeInterval,
            completion: (() -> Void)?
        )
        case textStyled(
            text: TextModel,
            cornerStyle: CornerStyle? = nil,
            insets: EdgeInsets = .zero,
            height: CGFloat? = nil,
            backgroundColor: Color? = nil
        )
        
        public var text: String? {
            switch self {
            case .text(let text):
                return text
            case .attributes(let attributes):
                return attributes.compactMap((\.text)).joined()
            case .attributedString(let text, _):
                return text
            case .animatedDecimal(_, _, let to, _, _, _, _):
                return to.toAmountString()
            case .animated(_, _, let to, _, _, _, _):
                return to.toAmountString()
            case .textStyled(let model, _, _, _, _):
                return model.text
            }
        }
    }
    
    public let accessibilityIdentifier: String?
    public let accessibility: Accessibility?
    public let model: TextModel?
    
    public init(
        accessibilityIdentifier: String? = nil,
        accessibility: Accessibility? = nil,
        model: TextModel?
    ) {
        self.accessibilityIdentifier = accessibilityIdentifier
        self.accessibility = accessibility
        self.model = model
    }
    
    // MARK: - Helpers
    public static func text(accessibilityIdentifier: String? = nil, accessibility: Accessibility? = nil, _ string: String?) -> Self {
        .init(accessibilityIdentifier: accessibilityIdentifier, accessibility: accessibility, model: .text(string))
    }
    
    public static func attributes(accessibilityIdentifier: String? = nil, _ attributes: [TextAttributes]) -> Self {
        .init(accessibilityIdentifier: accessibilityIdentifier, model: .attributes(attributes))
    }
    
    public static func attributedString(
        accessibilityIdentifier: String? = nil,
        _ string: String?,
        config: HTMLAttributedStringConfig? = .default
    ) -> Self {
        .init(accessibilityIdentifier: accessibilityIdentifier, model: .attributedString(string, config: config))
    }
    
    // Backward-compatible helper for call sites that still pass font/color.
    public static func attributedString(
        accessibilityIdentifier: String? = nil,
        _ string: String?,
        _ font: Font,
        _ color: Color
    ) -> Self {
        .init(
            accessibilityIdentifier: accessibilityIdentifier,
            model: .attributedString(
                string,
                config: .init(size: font.pointSize, color: color)
            )
        )
    }
    
    public static func animatedDecimal(
        accessibilityIdentifier: String? = nil,
        id: String? = nil,
        from: Decimal,
        to: Decimal,
        mapToString: ((Decimal) -> TextModel)?,
        animationStyle: LabelAnimationStyle,
        duration: TimeInterval,
        completion: (() -> Void)?
    ) -> Self {
        .init(
            accessibilityIdentifier: accessibilityIdentifier,
            model: .animatedDecimal(
                id: id,
                from: from,
                to: to,
                mapToString: mapToString,
                animationStyle: animationStyle,
                duration: duration,
                completion: completion
            )
        )
    }
    
    @available(*, deprecated, message: "Animated double is going to be deprecated. Use animatedDecimal instead")
    public static func animated(
        accessibilityIdentifier: String? = nil,
        id: String? = nil,
        _ from: Double,
        _ to: Double,
        mapToString: ((Double) -> TextModel)?,
        animationStyle: LabelAnimationStyle,
        duration: TimeInterval,
        completion: (() -> Void)?
    ) -> Self {
        .init(
            accessibilityIdentifier: accessibilityIdentifier,
            model: .animated(
                id: id,
                from,
                to,
                mapToString: mapToString,
                animationStyle: animationStyle,
                duration: duration,
                completion: completion
            )
        )
    }
    
    public static func textStyled(
        accessibilityIdentifier: String? = nil,
        text: TextModel,
        cornerStyle: CornerStyle? = nil,
        insets: EdgeInsets = .zero,
        height: CGFloat? = nil,
        backgroundColor: Color? = nil
    ) -> Self {
        .init(
            accessibilityIdentifier: accessibilityIdentifier,
            model: .textStyled(
                text: text,
                cornerStyle: cornerStyle,
                insets: insets,
                height: height,
                backgroundColor: backgroundColor
            )
        )
    }
}

#if canImport(UIKit)
import UIKit

extension Label: TextOutput {
    public func display(model: TextOutputPresentableModel?) {
        isHidden = model == nil
        accessibilityIdentifier = model?.accessibilityIdentifier
        accessibilityLabel = model?.accessibility?.label
        accessibilityHint = model?.accessibility?.hint
        guard let model = model?.model else { return }
        display(textModel: model)
        let tappable = attributes.contains(where: { $0.onTap != nil && $0.range != nil })
        isAccessibilityElement = true
        accessibilityTraits = tappable ? [.button] : [.staticText]
    }
    
    public func display(textModel: TextOutputPresentableModel.TextModel?) {
        isHidden = textModel == nil
        guard let model = textModel else {  return }
        hideShimmer()
        switch model {
        case .text(let text):
            display(text: text)
        case .attributes(let attributes):
            display(attributes: attributes)
        case .animatedDecimal(let id, let startAmount, let endAmount, let mapToString, let animationStyle, let duration, let completion):
            display(id: id, from: startAmount, to: endAmount, mapToString: mapToString, animationStyle: animationStyle, duration: duration, completion: completion)
        case .animated(let id, let startAmount, let endAmount, let mapToString, let animationStyle, let duration, let completion):
            let mapper: ((Decimal) -> TextOutputPresentableModel.TextModel)? = if let mapToString { { mapToString($0.doubleValue) } } else { nil }
            display(id: id, from: startAmount.asDecimal(), to: endAmount.asDecimal(), mapToString: mapper, animationStyle: animationStyle, duration: duration, completion: completion)
        case .textStyled(
            let text,
            let cornerStyle,
            let insets,
            _, // MARK: TODO ?
            let backgroundColor
        ):
            display(textModel: text)
            self.cornerStyle = cornerStyle
            
            self.textInsets = insets.asUIEdgeInsets
            if let backgroundColor {
                self.backgroundColor = backgroundColor
            }
        case .attributedString(let htmlString, let config):
            display(htmlString: htmlString, config: config)
        }
    }
    
    public func display(text: String?) {
        isHidden = text.isEmpty
        self.text = text?.removingPercentEncoding ?? text ?? ""
    }

    public func display(htmlString: String?, config: HTMLAttributedStringConfig? = .default) {
        clearAnimationModel()

        let attributed = htmlString?.asHtmlAttributedString(config: config)
        isHidden = attributed == nil
        self.attributedText = attributed
    }
    
    public func display(attributes: [TextAttributes]) {
        isHidden = attributes.isEmpty
        self.attributes = attributes.map { attribute in
            var updatedAttribute = attribute
            updatedAttribute.text = attribute.text.removingPercentEncoding ?? attribute.text
            return updatedAttribute
        }
    }
    
    public func display(id: String? = nil, from startAmount: Double, to endAmount: Double, mapToString: ((Double) -> TextOutputPresentableModel.TextModel)?, animationStyle: LabelAnimationStyle = .none, duration: TimeInterval = 1.0, completion: (() -> Void)? = nil) {
        let mapper: ((Decimal) -> TextOutputPresentableModel.TextModel)? = if let mapToString { { mapToString($0.doubleValue) } } else { nil }
        display(id: id, from: startAmount.asDecimal(), to: endAmount.asDecimal(), mapToString: mapper, animationStyle: .none, duration: 1.0, completion: nil)
    }
    
    public func display(id: String? = nil, from startAmount: Decimal, to endAmount: Decimal, mapToString: ((Decimal) -> TextOutputPresentableModel.TextModel)?, animationStyle: LabelAnimationStyle = .none, duration: TimeInterval = 1.0, completion: (() -> Void)? = nil) {
        if let id, id == currentAnimatedModelID, endAmount == currentAnimatedTarget {
            return
        }
        
        animation?.cancel()
        animation = CountingLabelAnimation(label: self)
        currentAnimatedTarget = endAmount
        
        animation?.startAnimation(fromValue: startAmount, to: endAmount, mapToString: mapToString, animationStyle: animationStyle, duration: duration, completion: { [weak self] in
            completion?()
        })
    }
    
    public func display(isHidden: Bool) {
        self.isHidden = isHidden
    }
}

open class Label: UILabel {
    public var textInsets: UIEdgeInsets = .zero {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }
    public var cornerStyle: CornerStyle?

    /// Updates multiline measurement from the label's laid-out width.
    /// Leave disabled when preferredMaxLayoutWidth is managed by the caller.
    /// Disabling preserves the last width until the caller changes it.
    public var automaticallyUpdatesPreferredMaxLayoutWidth = false {
        didSet {
            guard automaticallyUpdatesPreferredMaxLayoutWidth != oldValue else { return }
            if automaticallyUpdatesPreferredMaxLayoutWidth {
                preferredMaxLayoutWidth = 0
            }
            invalidateIntrinsicContentSize()
            setNeedsLayout()
        }
    }
    
    let layoutManager = NSLayoutManager()
    let textContainer = NSTextContainer(size: CGSize.zero)
    var textStorage = NSTextStorage()

    public init(
        backgroundColor: UIColor? = .clear,
        isHidden: Bool = false,
        translatesAutoresizingMaskIntoConstraints: Bool = false,
        font: UIFont? = nil,
        textColor: UIColor = .darkText,
        textAlignment: NSTextAlignment = .natural,
        numberOfLines: Int = 0,
        minimumScaleFactor: CGFloat = 0,
        adjustsFontSizeToFitWidth: Bool = false,
        isUserInteractionEnabled: Bool = true,
        cornerStyle: CornerStyle? = nil,
        textInsets: UIEdgeInsets = .zero,
        automaticallyUpdatesPreferredMaxLayoutWidth: Bool = false
    ) {
        super.init(frame: .zero)

        self.automaticallyUpdatesPreferredMaxLayoutWidth = automaticallyUpdatesPreferredMaxLayoutWidth
        self.isHidden = isHidden
        self.backgroundColor = backgroundColor
        if let font = font { self.font = font }
        self.isUserInteractionEnabled = isUserInteractionEnabled
        self.textAlignment = textAlignment
        self.minimumScaleFactor = minimumScaleFactor
        self.adjustsFontSizeToFitWidth = adjustsFontSizeToFitWidth
        self.translatesAutoresizingMaskIntoConstraints = translatesAutoresizingMaskIntoConstraints
        self.textColor = textColor
        self.numberOfLines = numberOfLines
        self.cornerStyle = cornerStyle
        self.textInsets = textInsets
        
        addGestureRecognizer(tapGesture)
        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = self.lineBreakMode
        textContainer.maximumNumberOfLines = self.numberOfLines
        layoutManager.addTextContainer(textContainer)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configuredTextAlignment = super.textAlignment
        
        self.backgroundColor = .clear
        self.isHidden = false
        self.translatesAutoresizingMaskIntoConstraints = false
        self.font = .systemFont(ofSize: 20)
        self.numberOfLines = 0
        self.minimumScaleFactor = 0
        self.adjustsFontSizeToFitWidth = false
        self.isUserInteractionEnabled = true
        
        addGestureRecognizer(tapGesture)
        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = self.lineBreakMode
        textContainer.maximumNumberOfLines = self.numberOfLines
        layoutManager.addTextContainer(textContainer)
    }

    open override func layoutSubviews() {
        super.layoutSubviews()

        textContainer.size = bounds.inset(by: textInsets).size

        guard automaticallyUpdatesPreferredMaxLayoutWidth,
              !isHidden, numberOfLines != 1, bounds.width > 0 else { return }

        let pixel = 1 / max(traitCollection.displayScale, 1)
        guard abs(preferredMaxLayoutWidth - bounds.width) >= pixel else { return }

        preferredMaxLayoutWidth = bounds.width
        invalidateIntrinsicContentSize()
    }

    open override func textRect(forBounds bounds: CGRect, limitedToNumberOfLines numberOfLines: Int) -> CGRect {
        let insetBounds = bounds.inset(by: textInsets)
        let textRect = super.textRect(forBounds: insetBounds, limitedToNumberOfLines: numberOfLines)
        return textRect.inset(by: UIEdgeInsets(
            top: -textInsets.top,
            left: -textInsets.left,
            bottom: -textInsets.bottom,
            right: -textInsets.right
        ))
    }

    open override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
        if let cornerStyle {
            applyCornerStyle(cornerStyle)
        }
    }

    open override var intrinsicContentSize: CGSize {
        let base = super.intrinsicContentSize
        guard let text = text, !text.isEmpty else {
            return CGSize(width: base.width, height: 0)
        }
        let animatedWidth = animation?.animatedTextMaxWidth.map {
            $0 + textInsets.left + textInsets.right
        } ?? 0
        return CGSize(width: max(animatedWidth, base.width), height: base.height)
    }

    open override var textAlignment: NSTextAlignment {
        get { super.textAlignment }
        set {
            if !isApplyingAttributedText {
                configuredTextAlignment = newValue
            }
            super.textAlignment = newValue
        }
    }

    public override var text: String? {
        get { super.text }
        set {
            if !isApplyingAttributedText {
                super.textAlignment = configuredTextAlignment
            }
            super.text = newValue
            if automaticallyUpdatesPreferredMaxLayoutWidth {
                preferredMaxLayoutWidth = 0
            }
            self.invalidateIntrinsicContentSize()
        }
    }

    public override var attributedText: NSAttributedString? {
        get { super.attributedText }
        set {
            let wasApplyingAttributedText = isApplyingAttributedText
            isApplyingAttributedText = true
            defer { isApplyingAttributedText = wasApplyingAttributedText }
            super.attributedText = newValue
            if automaticallyUpdatesPreferredMaxLayoutWidth {
                preferredMaxLayoutWidth = 0
            }
        }
    }

    // UILabel adopts alignment from attributed text; keep the caller's configuration separately.
    private var configuredTextAlignment: NSTextAlignment = .natural
    private var isApplyingAttributedText = false
    
    private var animation: CountingLabelAnimation?
    private var currentAnimatedTarget: Decimal?
    private var currentAnimatedModelID: String?
    
    lazy var tapGesture: UITapGestureRecognizer = {
        let gesture = UITapGestureRecognizer(target: self, action: nil)
        gesture.delegate = self
        return gesture
    }()
    
    private var attributes: [TextAttributes] = [] {
        didSet {
            guard !attributes.isEmpty else {
                attributedText = nil
                return
            }
            let combinedAttributedString = attributes.makeNSAttributedString(font: font, textColor: textColor, textAlignment: configuredTextAlignment)
            attributedText = combinedAttributedString
            self.textStorage = NSTextStorage(attributedString: combinedAttributedString)
            self.textStorage.addLayoutManager(layoutManager)
        }
    }
    
    private func clearAnimationModel() {
        animation?.resetAnimatedTextMaxWidth()
    }
    
    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        configuredTextAlignment = super.textAlignment
    }
    
    deinit {
        animation?.invalidate()
        animation = nil
    }
}

public extension Label {
    @discardableResult
    func append(_ attributedTexts: TextAttributes...) -> Self {
        attributedTexts.forEach { attribute in
            self.attributes.append(attribute)
        }
        return self
    }
    
    func removeAttributes() {
        self.attributes.removeAll()
        self.attributedText = nil
    }
}

extension Label: UIGestureRecognizerDelegate {
    open override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer == tapGesture else { return true }
        
        // Configure the text container
        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = self.lineBreakMode
        textContainer.maximumNumberOfLines = self.numberOfLines
        textContainer.size = self.bounds.size
        
        let point = gestureRecognizer.location(in: self)
        
        for attribute in attributes {
            guard let range = attribute.range else { continue }
            if NSLayoutManager.didTapAttributedTextInLabel(
                point: point,
                layoutManager: layoutManager,
                textStorage: textStorage,
                textContainer: textContainer,
                textAlignment: attribute.textAlignment ?? configuredTextAlignment,
                inRange: range
            ), let onTap = attribute.onTap {
                onTap()
                return true
            }
        }
        return false
    }
}

extension TextOutputPresentableModel.TextModel {
    func width(usingFont font: Font) -> CGFloat {
        let attributedString: NSAttributedString = switch self {
        case .attributes(var attributes):
            attributes.makeNSAttributedString(font: font)
        case .text(let text):
            NSAttributedString(string: text ?? "", attributes: [.font: font])
        default:
            NSAttributedString()
        }
        let size = attributedString.size()
        return ceil(size.width)
    }
}
#endif
