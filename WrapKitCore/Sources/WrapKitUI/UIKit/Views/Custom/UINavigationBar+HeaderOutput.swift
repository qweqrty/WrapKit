#if canImport(UIKit) && !os(watchOS)
import UIKit
import ObjectiveC

private var nativeHeaderStateKey: UInt8 = 0

public extension UIViewController {
    /// Retained by this screen's navigation item; safe to bind before push.
    var headerOutput: NavigationItemHeaderOutput {
        let output = navigationItem.nativeHeaderOutput
        output.viewController = self
        output.navigationBar = navigationController?.navigationBar
        return output
    }

    /// Restores this screen's visibility without installing a navigation delegate.
    func activateNavigationHeader(animated: Bool = false) {
        guard let navigationController else { return }
        if objc_getAssociatedObject(navigationItem, &nativeHeaderStateKey) == nil {
            // Keep headerless screens hidden, including cancelled interactive pops.
            headerOutput.display(isHidden: true)
        }
        navigationController.navigationBar.activateHeader(for: self, animated: animated)
    }
}

extension UINavigationBar: HeaderOutput {
    /// For a standalone bar, display methods create an item if necessary.
    /// In a navigation controller, bind the presenter using `headerOutput(for:)`
    /// so updates from an inactive screen cannot change the visible screen.
    private var currentHeaderOutput: NavigationItemHeaderOutput {
        if let item = topItem { return item.nativeHeaderOutput }
        let item = UINavigationItem()
        setItems([item], animated: false)
        return item.nativeHeaderOutput
    }

    /// Available before the first title model, so a factory can wire an existing shimmer.
    public var headerTitleLabel: Label { currentHeaderOutput.headerTitleLabel }

    public func display(primeTrailingMenu menu: UIMenu?) {
        currentHeaderOutput.display(primeTrailingMenu: menu)
    }

    /// The navigation item retains the output, including when the presenter uses
    /// `weakReferenced`. The output holds only weak references to its owners.
    public func headerOutput(for viewController: UIViewController) -> any HeaderOutput {
        let output = viewController.navigationItem.nativeHeaderOutput
        output.viewController = viewController
        output.navigationBar = self
        return output
    }

    /// Call from the owning controller's `viewWillAppear`, after `super`, to
    /// restore visibility on push/pop. Do not hide the bar in viewWillDisappear.
    public func activateHeader(for viewController: UIViewController, animated: Bool = false) {
        let output = viewController.navigationItem.nativeHeaderOutput
        output.viewController = viewController
        output.navigationBar = self
        if let navigationController = viewController.navigationController,
           navigationController.navigationBar === self {
            navigationController.setNavigationBarHidden(output.hidden, animated: animated)
            viewController.transitionCoordinator?.notifyWhenInteractionChanges { [weak self] context in
                guard context.isCancelled,
                      let restored = context.viewController(forKey: .from),
                      let self else { return }
                let restoredOutput = objc_getAssociatedObject(restored.navigationItem, &nativeHeaderStateKey) as? NavigationItemHeaderOutput
                navigationController.setNavigationBarHidden(restoredOutput?.hidden ?? true, animated: true)
                self.setNeedsLayout()
            }
        } else {
            isHidden = output.hidden
        }
    }

    public func display(model: HeaderPresentableModel?) {
        currentHeaderOutput.navigationBar = self
        currentHeaderOutput.display(model: model)
    }

    public func display(style: HeaderPresentableModel.Style?) {
        currentHeaderOutput.display(style: style)
    }

    public func display(centerView: HeaderPresentableModel.CenterView?) {
        currentHeaderOutput.display(centerView: centerView)
    }

    public func display(leadingCard: CardViewPresentableModel?) {
        currentHeaderOutput.display(leadingCard: leadingCard)
    }

    public func display(primeTrailingImage: ButtonPresentableModel?) {
        currentHeaderOutput.display(primeTrailingImage: primeTrailingImage)
    }

    public func display(secondaryTrailingImage: ButtonPresentableModel?) {
        currentHeaderOutput.display(secondaryTrailingImage: secondaryTrailingImage)
    }

    public func display(tertiaryTrailingImage: ButtonPresentableModel?) {
        currentHeaderOutput.display(tertiaryTrailingImage: tertiaryTrailingImage)
    }

    public func display(isHidden: Bool) {
        currentHeaderOutput.navigationBar = self
        currentHeaderOutput.display(isHidden: isHidden)
    }
}

private extension UINavigationItem {
    var nativeHeaderOutput: NavigationItemHeaderOutput {
        if let output = objc_getAssociatedObject(self, &nativeHeaderStateKey) as? NavigationItemHeaderOutput {
            return output
        }
        let output = NavigationItemHeaderOutput(item: self)
        objc_setAssociatedObject(self, &nativeHeaderStateKey, output, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return output
    }
}

public final class NavigationItemHeaderOutput: HeaderOutput {
    weak var viewController: UIViewController?
    weak var navigationBar: UINavigationBar? {
        didSet {
            guard navigationBar !== oldValue else { return }
            cancelAxisObservation?()
            cancelAxisObservation = nil
            #if os(iOS) && compiler(>=6.4)
            if #available(iOS 27.1, *), let navigationBar {
                MainActor.assumeIsolated {
                    let registration = navigationBar.registerForTraitChanges(
                        [UITraitHorizontalSizeClass.self] + UITraitCollection.systemTraitsAffectingVerticalBarEdge
                    ) {
                        [weak self] (_: UINavigationBar, _: UITraitCollection) in
                        self?.updateAdaptiveAxes()
                    }
                    cancelAxisObservation = { [weak navigationBar] in
                        MainActor.assumeIsolated { navigationBar?.unregisterForTraitChanges(registration) }
                    }
                    updateAdaptiveAxes()
                }
            }
            #endif
        }
    }
    private var cancelAxisObservation: (() -> Void)?
    private let adaptiveAxisItems = NSHashTable<UIBarButtonItem>.weakObjects()

    #if os(iOS) && compiler(>=6.4)
    @available(iOS 27.1, *)
    private func configureAxis(for item: UIBarButtonItem, supportsVertical: Bool) {
        if supportsVertical { adaptiveAxisItems.add(item) } else { adaptiveAxisItems.remove(item) }
        let sizeClass = navigationBar?.traitCollection.horizontalSizeClass
            ?? viewController?.traitCollection.horizontalSizeClass
        item.axisBehavior = supportsVertical && sizeClass != .regular ? .verticalPreferred : .horizontalOnly
    }

    @available(iOS 27.1, *)
    private func updateAdaptiveAxes() {
        var changed = false
        for item in adaptiveAxisItems.allObjects {
            let previous = item.axisBehavior
            configureAxis(for: item, supportsVertical: true)
            changed = changed || previous != item.axisBehavior
        }
        guard changed, let item else { return }
        // Updating axisBehavior alone does not rebuild the bar's placement groups.
        // Reinstall the same actions so transitions preserve callbacks and state.
        let leading = item.leftBarButtonItems
        let trailing = item.rightBarButtonItems
        item.setLeftBarButtonItems(nil, animated: false)
        item.setRightBarButtonItems(nil, animated: false)
        item.setLeftBarButtonItems(leading, animated: false)
        item.setRightBarButtonItems(trailing, animated: false)
        navigationBar?.setNeedsLayout()
    }
    #endif
    private weak var item: UINavigationItem?
    private(set) var hidden = false
    private var syncedNavigationItemTitle: String?

    private let titles = VKeyValueFieldView(
        keyLabel: Label(font: .systemFont(ofSize: 18), textColor: .black, textAlignment: .center, numberOfLines: 1),
        valueLabel: Label(isHidden: true, font: .systemFont(ofSize: 14), textColor: .black, textAlignment: .center, numberOfLines: 1)
    )
    public var headerTitleLabel: Label { titles.keyLabel }

    public func display(primeTrailingMenu menu: UIMenu?) {
        primeTrailingMenu = menu
        #if !os(tvOS)
        renderedTrailingItems[0]?.menu = menu
        if renderedTrailingItems[0]?.customView == nil {
            renderedTrailingItems[0]?.primaryAction = menu == nil ? primeTrailingAction : nil
        }
        buttons[0]?.menu = menu
        buttons[0]?.showsMenuAsPrimaryAction = menu != nil
        #endif
    }

    private let titledImage: TitledView<WrapperView<ImageView>> = {
        let view = TitledView(contentView: WrapperView(
            contentView: ImageView(),
            contentViewConstraints: { contentView, _ in contentView.centerInSuperview() }
        ))
        view.closingTitleVFieldView.keyLabel.textAlignment = .center
        view.closingTitleVFieldView.keyLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        view.closingTitleVFieldView.keyLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        view.contentView.contentView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        view.closingTitleVFieldView.valueLabel.textAlignment = .center
        view.closingTitleVFieldView.isHidden = false
        return view
    }()
    private var headerStyle: HeaderPresentableModel.Style?
    private var isUpdatingModel = false
    private var cardStorage: CardView?
    private var card: CardView {
        if let cardStorage { return cardStorage }
        let view = CardView()
        view.vStackView.layoutMargins = .init(top: 0, left: 10, bottom: 0, right: 10)
        view.hStackView.spacing = 8
        view.bottomSeparatorView.isHidden = true
        view.trailingImageWrapperView.isHidden = true
        view.subtitleLabel.isHidden = true
        view.subtitleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.subtitleLabel.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
        // Each field already has two labels. Wrapping either label needs more
        // than the native bar's height and truncates even short pairs of titles.
        for titles in [view.titleViews, view.leadingTitleViews, view.trailingTitleViews] {
            titles.keyLabel.numberOfLines = 1
            titles.valueLabel.numberOfLines = 1
        }
        if let style = headerStyle {
            view.leadingImageView.tintColor = style.primeColor
            view.titleViews.keyLabel.font = style.primeFont
            view.titleViews.keyLabel.textColor = style.primeColor
        }
        cardStorage = view
        return view
    }
    private var buttons: [Button?] = [nil, nil, nil]
    private var buttonTitleColors: [UIColor?] = [nil, nil, nil]
    private var buttonImageTintColors: [UIColor?] = [nil, nil, nil]
    private var buttonImages: [UIImage?] = [nil, nil, nil]
    private var buttonEnabled = [true, true, true]
    private func customButton(at index: Int) -> Button {
        if let button = buttons[index] { return button }
        let button = Button(contentInset: isAvailableOS26 && isLiquidGlassEnabled
            ? .init(top: 11, left: 11, bottom: 11, right: 11)
            : .init(top: 0, left: 8, bottom: 0, right: 8))
        #if os(iOS)
        if #available(iOS 26, *) {
            button.configuration = .glass()
            button.configuration?.cornerStyle = .capsule
            MainActor.assumeIsolated {
                button.registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) {
                    [weak self] (_: Button, _: UITraitCollection) in
                    self?.updateButtonImage(at: index)
                }
            }
        }
        #endif
        button.isHidden = true
        button.tintColor = primeColor
        buttons[index] = button
        return button
    }
    private var visibleButtons = [false, false, false]
    private var renderedTrailingItems: [UIBarButtonItem?] = [nil, nil, nil]
    private var primeTrailingAction: UIAction?
    private var primeTrailingMenu: UIMenu?
    private var primeColor: UIColor?
    private var hasCustomLeadingStyle = false
    private var hasCustomButtonStyle = [false, false, false]
    private var primeTrailingTextPresentation: TextOnlyButtonPresentation?

    private var cardConstraints: [NSLayoutConstraint] = []
    private lazy var titleHost = makeTitleHost(titles)
    private lazy var imageHost = NativeHeaderTitleView(content: titledImage, fitsHeight: true)
    private let leadingHost = UIView()
    private lazy var leadingSizedHost = NativeHeaderContentView(content: leadingHost)
    private lazy var leadingItem = makeBarItem(leadingSizedHost)
    private var trailingItems: [UIBarButtonItem?] = [nil, nil, nil]
    private lazy var glass: UIView = {
        #if os(iOS)
        if #available(iOS 26, *) {
            let effect = UIGlassEffect(style: .regular)
            effect.isInteractive = true
            let view = UIVisualEffectView(effect: effect)
            view.cornerConfiguration = .capsule()
            return view
        }
        #endif
        return UIView()
    }()

    init(item: UINavigationItem) {
        self.item = item
        #if !os(tvOS)
        item.hidesBackButton = true
        item.largeTitleDisplayMode = .never
        #endif
        item.titleView = UIView()
        #if !os(tvOS)
        item.leftItemsSupplementBackButton = false
        #endif
    }

    public func display(model: HeaderPresentableModel?) {
        display(isHidden: model == nil)
        guard let model else {
            syncNavigationItemTitle(nil)
            return
        }
        isUpdatingModel = true
        defer {
            isUpdatingModel = false
            updateTrailingItems()
            invalidateLayout()
        }
        // Preserve the legacy renderer's styling precedence.
        display(centerView: model.centerView)
        display(style: model.style)
        display(leadingCard: model.leadingCard)
        display(primeTrailingImage: model.primeTrailingImage)
        display(secondaryTrailingImage: model.secondaryTrailingImage)
        display(tertiaryTrailingImage: model.tertiaryTrailingImage)
    }

    public func display(style: HeaderPresentableModel.Style?) {
        guard let style else { return }
        headerStyle = style
        let appearance = UINavigationBarAppearance()
        if style.backgroundColor.cgColor.alpha < 1 {
            appearance.configureWithTransparentBackground()
        } else {
            appearance.configureWithOpaqueBackground()
        }
        appearance.backgroundColor = style.backgroundColor
        appearance.shadowColor = .clear
        item?.standardAppearance = appearance
        item?.scrollEdgeAppearance = appearance
        item?.compactAppearance = appearance
        item?.compactScrollEdgeAppearance = appearance
        primeColor = style.primeColor
        item?.leftBarButtonItem?.tintColor = style.primeColor
        if let button = item?.leftBarButtonItem?.customView as? AdaptiveHeaderButton {
            button.titleFont = style.primeFont
            button.tintColor = style.primeColor
        }
        renderedTrailingItems.compactMap { $0 }.forEach { $0.tintColor = style.primeColor }
        cardStorage?.leadingImageView.tintColor = style.primeColor
        for (index, button) in buttons.enumerated() {
            button?.tintColor = style.primeColor
            button?.textColor = buttonTitleColors[index] ?? style.primeColor
            updateButtonImage(at: index)
        }
        cardStorage?.titleViews.keyLabel.font = style.primeFont
        cardStorage?.titleViews.keyLabel.textColor = style.primeColor
        titles.keyLabel.font = style.primeFont
        titles.keyLabel.textColor = style.primeColor
        titles.keyLabel.numberOfLines = style.numberOfLines
        titles.valueLabel.font = style.secondaryFont
        titles.valueLabel.textColor = style.secondaryColor
        titles.valueLabel.numberOfLines = style.numberOfLines
        titledImage.closingTitleVFieldView.keyLabel.font = style.secondaryFont
        titledImage.closingTitleVFieldView.keyLabel.textColor = style.secondaryColor
        invalidateLayout()
    }

    public func display(centerView: HeaderPresentableModel.CenterView?) {
        switch centerView {
        case .keyValue(let pair):
            syncNavigationItemTitle(pair.first?.model?.text)
            titles.display(model: pair)
            item?.titleView = pair.first == nil && pair.second == nil ? nil : titleHost
        case .titledImage(let pair):
            syncNavigationItemTitle(pair.second?.model?.text)
            titledImage.closingTitleVFieldView.keyLabel.display(model: pair.second)
            titledImage.contentView.contentView.display(model: pair.first)
            // In compact bars, shrink the logo before clipping the caption.
            titledImage.contentView.contentView.anchoredConstraints?.height?.priority = .defaultHigh
            item?.titleView = pair.first == nil && pair.second == nil ? nil : imageHost
        case nil:
            syncNavigationItemTitle(nil)
            item?.titleView = nil
        }
        // An empty custom title suppresses fallback to the controller's title.
        if item?.titleView == nil { item?.titleView = UIView() }
        invalidateLayout()
    }

    private func syncNavigationItemTitle(_ title: String?) {
        guard let item else { return }
        let currentTitle = item.title
        guard currentTitle?.isEmpty ?? true || currentTitle == syncedNavigationItemTitle else { return }
        item.title = title
        syncedNavigationItemTitle = title
    }

    public func display(leadingCard: CardViewPresentableModel?) {
        if leadingCard?.style != nil { hasCustomLeadingStyle = true }
        guard leadingCard != nil else {
            item?.leftBarButtonItem = nil
            return
        }
        // A simple back/close icon is a native action, so UIKit can relocate it.
        // Rich cards retain the existing renderer and all their callbacks.
        if let model = leadingCard,
           isAdaptiveTitle(model.title), model.leadingTitles == nil, model.trailingTitles == nil,
           model.subTitle == nil, model.valueTitle == nil, model.backgroundImage == nil,
           model.secondaryLeadingImage == nil, model.trailingImage == nil,
           model.secondaryTrailingImage == nil, model.bottomImage == nil,
           model.bottomSeparator == nil, model.switchControl == nil,
           !hasCustomLeadingStyle, !model.isGradientBorderEnabled,
           model.onLongPress == nil, model.leadingImage?.onLongPress == nil,
           case let .asset(image)? = model.leadingImage?.image, let image {
            let action = UIAction(
                title: model.title?.model?.text ?? "",
                image: image
            ) { _ in (model.onPress ?? model.leadingImage?.onPress)?() }
            let nativeItem: UIBarButtonItem
            if let title = model.title?.model?.text, !title.isEmpty {
                let button = AdaptiveHeaderButton(
                    title: title, textModel: model.title?.model, image: image, font: headerStyle?.primeFont, action: action
                )
                button.tintColor = primeColor
                button.isEnabled = model.isUserInteractionEnabled ?? true
                button.accessibilityIdentifier = model.accessibilityIdentifier
                button.accessibilityLabel = model.accessibility?.label ?? title
                button.accessibilityHint = model.accessibility?.hint
                nativeItem = UIBarButtonItem(customView: button)
            } else {
                nativeItem = UIBarButtonItem(primaryAction: action)
                nativeItem.isAccessibilityElement = true
            }
            nativeItem.tintColor = primeColor
            nativeItem.isEnabled = model.isUserInteractionEnabled ?? true
            nativeItem.accessibilityIdentifier = model.accessibilityIdentifier
            nativeItem.accessibilityLabel = model.accessibility?.label ?? model.leadingImage?.accessibility?.label
            nativeItem.accessibilityHint = model.accessibility?.hint
            #if os(iOS)
            if #available(iOS 26, *) { nativeItem.sharesBackground = false }
            #endif
            #if os(iOS) && compiler(>=6.4)
            if #available(iOS 27.1, *) { configureAxis(for: nativeItem, supportsVertical: true) }
            #endif
            item?.leftBarButtonItem = nativeItem
            invalidateLayout()
            return
        }
        card.display(model: leadingCard)
        NSLayoutConstraint.deactivate(cardConstraints)
        card.removeFromSuperview()
        glass.removeFromSuperview()
        let interactive = !(card.gestureRecognizers?.isEmpty ?? true)
        let parent: UIView
        if interactive {
            leadingHost.addSubview(glass)
            parent = (glass as? UIVisualEffectView)?.contentView ?? glass
            cardConstraints = pin(glass, to: leadingHost)
            #if os(iOS)
            if #available(iOS 26, *) {
                // Center small cards in a button-sized capsule; compact bars may still compress it.
                let minimumHeight = glass.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
                minimumHeight.priority = .defaultHigh
                minimumHeight.isActive = true
                cardConstraints.append(minimumHeight)
            }
            #endif
        } else {
            parent = leadingHost
            cardConstraints = []
        }
        parent.addSubview(card)
        cardConstraints += pin(card, to: parent)
        leadingItem.title = leadingCard?.accessibility?.label
        leadingItem.accessibilityIdentifier = leadingCard?.accessibilityIdentifier
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            let size = leadingSizedHost.intrinsicContentSize
            configureAxis(for: leadingItem, supportsVertical: size.width <= 44 && size.height <= 44)
        }
        #endif
        item?.leftBarButtonItem = leadingItem
        invalidateLayout()
    }

    public func display(primeTrailingImage: ButtonPresentableModel?) { display(button: primeTrailingImage, at: 0) }
    public func display(secondaryTrailingImage: ButtonPresentableModel?) { display(button: secondaryTrailingImage, at: 1) }
    public func display(tertiaryTrailingImage: ButtonPresentableModel?) { display(button: tertiaryTrailingImage, at: 2) }

    private func isAdaptiveTitle(_ title: TextOutputPresentableModel?) -> Bool {
        guard let model = title?.model else { return true }
        switch model {
        case .text:
            return true
        case .attributes(let attributes):
            // Keep independently tappable spans and attachments in CardView.
            return attributes.allSatisfy {
                $0.onTap == nil && $0.leadingImage == nil && $0.trailingImage == nil
            }
        default:
            return false
        }
    }

    private func display(button: ButtonPresentableModel?, at index: Int) {
        let textPresentation = index == 0 ? button.flatMap(TextOnlyButtonPresentation.init) : nil
        defer {
            if index == 0 { primeTrailingTextPresentation = textPresentation }
        }
        visibleButtons[index] = button != nil
        buttonImages[index] = button?.image
        if let style = button?.style {
            hasCustomButtonStyle[index] = true
            buttonTitleColors[index] = style.titleColor
            buttonImageTintColors[index] = style.imageTintColor
        }
        guard let button else {
            buttons[index]?.display(model: nil)
            renderedTrailingItems[index] = nil
            updateTrailingItems()
            invalidateLayout()
            return
        }
        if let textPresentation, textPresentation == primeTrailingTextPresentation,
           let barItem = renderedTrailingItems[index] {
            UIView.performWithoutAnimation {
                if barItem.customView != nil {
                    buttons[index]?.displayTitleWithoutAnimation(button.title)
                    barItem.customView?.invalidateIntrinsicContentSize()
                } else {
                    let action = UIAction(title: button.title ?? "") { _ in }
                    primeTrailingAction = action
                    if primeTrailingMenu == nil { barItem.primaryAction = action }
                }
                barItem.title = button.title
                navigationBar?.layoutIfNeeded()
            }
            return
        }
        if let enabled = button.enabled { buttonEnabled[index] = enabled }
        let barItem: UIBarButtonItem
        if !hasCustomButtonStyle[index], button.height == nil, button.width == nil, button.spacing == nil, button.contentInset == nil,
           button.image == nil || button.title == nil {
            let model = button
            let action = UIAction(title: model.title ?? model.accessibility?.label ?? "", image: model.image) { _ in
                model.onPress?()
            }
            let native = UIBarButtonItem(primaryAction: action)
            // Expose the item, not UIKit's image-only fallback without its identifier.
            native.isAccessibilityElement = true
            native.tintColor = primeColor
            native.isEnabled = buttonEnabled[index]
            native.accessibilityLabel = model.accessibility?.label
            native.accessibilityHint = model.accessibility?.hint
            barItem = native
        } else {
            let custom = customButton(at: index)
            #if os(iOS)
            if #available(iOS 26, *) {
                if button.isGlassEffectEnabled == false {
                    custom.configuration = nil
                } else if custom.configuration == nil {
                    // A title set without a configuration would leak into the glass one.
                    custom.setTitle(nil, for: .normal)
                    custom.configuration = .glass()
                    custom.configuration?.cornerStyle = .capsule
                }
            }
            #endif
            custom.display(model: button)
            if let color = buttonTitleColors[index] ?? primeColor {
                custom.textColor = color
            }
            updateButtonImage(at: index)
            custom.display(enabled: buttonEnabled[index])
            #if !os(tvOS)
            if index == 0 {
                custom.menu = primeTrailingMenu
                custom.showsMenuAsPrimaryAction = primeTrailingMenu != nil
            }
            #endif
            if trailingItems[index] == nil {
                trailingItems[index] = makeBarItem(NativeHeaderContentView(content: custom))
            }
            barItem = trailingItems[index]!
        }
        renderedTrailingItems[index] = barItem
        if index == 0 {
            primeTrailingAction = barItem.primaryAction
            #if !os(tvOS)
            barItem.menu = primeTrailingMenu
            if primeTrailingMenu != nil { barItem.primaryAction = nil }
            #endif
        }
        barItem.title = button.title ?? button.accessibility?.label
        barItem.accessibilityIdentifier = button.accessibilityIdentifier
        #if os(iOS)
        if #available(iOS 26, *) {
            barItem.sharesBackground = false
            // Custom controls supply their own glass; native items can opt out.
            barItem.hidesSharedBackground = barItem.customView != nil || button.isGlassEffectEnabled == false
        }
        #endif
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            if let custom = barItem.customView {
                let size = custom.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
                configureAxis(for: barItem, supportsVertical: button.title == nil && size.width <= 44 && size.height <= 44)
            } else if button.image != nil {
                configureAxis(for: barItem, supportsVertical: true)
            }
        }
        #endif
        updateTrailingItems()
        invalidateLayout()
    }

    private func updateButtonImage(at index: Int) {
        #if os(iOS)
        guard #available(iOS 26, *), let button = buttons[index],
              let image = buttonImages[index], image.renderingMode != .alwaysOriginal,
              let color = buttonImageTintColors[index] ?? primeColor else { return }
        // Glass can render template icons in its default monochrome instead of the header tint.
        // Keep the source image so later style/appearance updates can recolor it.
        button.display(image: image.withTintColor(color.resolvedColor(with: button.traitCollection), renderingMode: .alwaysOriginal))
        #endif
    }

    private func updateTrailingItems() {
        guard !isUpdatingModel else { return }
        // UIKit lists trailing items from the outer edge inward.
        item?.rightBarButtonItems = renderedTrailingItems.reversed().compactMap { $0 }
    }

    public func display(isHidden: Bool) {
        hidden = isHidden
        if let controller = viewController {
            guard let navigationController = controller.navigationController,
                  navigationController.topViewController === controller else { return }
            navigationBar = navigationController.navigationBar
            navigationController.setNavigationBarHidden(isHidden, animated: false)
        } else if navigationBar?.topItem === item {
            navigationBar?.isHidden = isHidden
        }
    }

    private func invalidateLayout() {
        guard !isUpdatingModel else { return }
        // Do not initialize unused custom controls while updating native items.
        item?.titleView?.invalidateIntrinsicContentSize()
        renderedTrailingItems.compactMap { $0?.customView }.forEach {
            $0.invalidateIntrinsicContentSize()
        }
        item?.leftBarButtonItem?.customView?.invalidateIntrinsicContentSize()
        item?.leftBarButtonItem?.customView?.setNeedsLayout()
        navigationBar?.setNeedsLayout()
    }

    private func makeTitleHost(_ content: UIView) -> UIView {
        NativeHeaderTitleView(content: content)
    }

    private struct TextOnlyButtonPresentation: Equatable {
        let accessibilityIdentifier: String?
        let accessibility: Accessibility?
        let spacing: CGFloat?
        let contentInset: EdgeInsets?
        let isGlassEffectEnabled: Bool?
        let height: CGFloat?
        let width: CGFloat?
        let style: ButtonStyle?
        let enabled: Bool?

        init?(_ model: ButtonPresentableModel) {
            guard model.title != nil, model.image == nil, model.onPress == nil else { return nil }
            accessibilityIdentifier = model.accessibilityIdentifier
            accessibility = model.accessibility
            spacing = model.spacing
            contentInset = model.contentInset
            isGlassEffectEnabled = model.isGlassEffectEnabled
            height = model.height
            width = model.width
            style = model.style
            enabled = model.enabled
        }
    }

    private func makeBarItem(_ view: UIView) -> UIBarButtonItem {
        let item = UIBarButtonItem(customView: view)
        #if os(iOS)
        if #available(iOS 26, *) {
            // The content already supplies the same glass as NavigationBar.
            item.hidesSharedBackground = true
        }
        #endif
        return item
    }

    private func pin(_ view: UIView, to parent: UIView) -> [NSLayoutConstraint] {
        view.translatesAutoresizingMaskIntoConstraints = false
        let constraints = [
            view.topAnchor.constraint(equalTo: parent.topAnchor),
            view.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            view.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ]
        NSLayoutConstraint.activate(constraints)
        return constraints
    }
}

/// UIKit moves this item between horizontal and vertical bars. Only its label
/// adapts to the system bar environment; there are no device or width checks.
private final class AdaptiveHeaderButton: UIButton {
    private let headerTitle: String
    private let textModel: TextOutputPresentableModel.TextModel?
    private let headerImage: UIImage
    private var configuredVerticalBar: Bool?
    private var configuredFont: UIFont?
    private var configuredTintColor: UIColor?
    var titleFont: UIFont? {
        didSet { setNeedsUpdateConfiguration() }
    }

    init(title: String, textModel: TextOutputPresentableModel.TextModel?, image: UIImage, font: UIFont?, action: UIAction) {
        headerTitle = title
        self.textModel = textModel
        headerImage = image
        titleFont = font
        super.init(frame: .zero)
        addAction(action, for: .touchUpInside)
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            registerForTraitChanges(UITraitCollection.systemTraitsAffectingVerticalBarEdge + [UITraitHorizontalSizeClass.self]) {
                (button: AdaptiveHeaderButton, _: UITraitCollection) in
                button.setNeedsUpdateConfiguration()
            }
        }
        #endif
        updateConfiguration()
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        setNeedsUpdateConfiguration()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        setNeedsUpdateConfiguration()
    }

    override func updateConfiguration() {
        super.updateConfiguration()
        var usesVerticalBar = false
        #if os(iOS) && compiler(>=6.4)
        if #available(iOS 27.1, *) {
            usesVerticalBar = traitCollection.verticalBarEdge != .unspecified && traitCollection.horizontalSizeClass != .regular
        }
        #endif
        guard configuredVerticalBar != usesVerticalBar || configuredFont != titleFont
                || configuredTintColor != tintColor else { return }
        configuredVerticalBar = usesVerticalBar
        configuredFont = titleFont
        configuredTintColor = tintColor
        var config = UIButton.Configuration.plain()
        config.image = headerImage
        config.title = usesVerticalBar ? nil : headerTitle
        config.imagePadding = usesVerticalBar ? 0 : 8
        config.contentInsets = .init(top: 11, leading: 11, bottom: 11, trailing: 11)
        if !usesVerticalBar, case .attributes(var attributes)? = textModel {
            config.title = nil
            config.attributedTitle = AttributedString(attributes.makeNSAttributedString(
                font: titleFont ?? .systemFont(ofSize: 18),
                textColor: tintColor ?? .label
            ))
        } else if let titleFont {
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = titleFont
                return outgoing
            }
        }
        configuration = config
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

/// Reports the content's natural size so UIKit can center the title and negotiate
/// space with bar buttons. An expanded intrinsic width shifts the title on updates.
private final class NativeHeaderTitleView: UIView {
    private let content: UIView
    private var contentWidth: NSLayoutConstraint!
    private var contentHeight: NSLayoutConstraint?
    private var measuredSize: CGSize?

    init(content: UIView, fitsHeight: Bool = false) {
        self.content = content
        super.init(frame: .zero)
        addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        contentWidth = content.widthAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            contentWidth, content.centerXAnchor.constraint(equalTo: centerXAnchor),
            content.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        if fitsHeight {
            contentHeight = content.heightAnchor.constraint(equalToConstant: 0)
            contentHeight?.isActive = true
        }
    }

    private var naturalSize: CGSize {
        if let measuredSize { return measuredSize }
        contentWidth.isActive = false
        contentHeight?.isActive = false
        let size = content.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        contentWidth.isActive = true
        contentHeight?.isActive = true
        measuredSize = size
        return size
    }

    override var intrinsicContentSize: CGSize {
        naturalSize
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: min(size.width, naturalSize.width),
               height: contentHeight == nil ? naturalSize.height : min(size.height, naturalSize.height))
    }

    override func invalidateIntrinsicContentSize() {
        measuredSize = nil
        super.invalidateIntrinsicContentSize()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        let width = min(naturalSize.width, max(0, bounds.width))
        if contentWidth.constant != width { contentWidth.constant = width }
        if let contentHeight {
            let height = min(naturalSize.height, max(0, bounds.height))
            if contentHeight.constant != height { contentHeight.constant = height }
        }
        super.layoutSubviews()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

/// Exposes Auto Layout content size to UINavigationBar without fixing the bar's
/// height or caching a screen width. UIKit remains responsible for compact bars.
private final class NativeHeaderContentView: UIView {
    private let content: UIView

    init(content: UIView) {
        self.content = content
        super.init(frame: .zero)
        addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: topAnchor),
            content.leadingAnchor.constraint(equalTo: leadingAnchor),
            content.trailingAnchor.constraint(equalTo: trailingAnchor),
            content.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    override var intrinsicContentSize: CGSize {
        content.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let fitting = content.systemLayoutSizeFitting(
            CGSize(width: size.width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .fittingSizeLevel,
            verticalFittingPriority: .fittingSizeLevel
        )
        return CGSize(width: min(size.width, fitting.width), height: min(size.height, fitting.height))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
#endif
