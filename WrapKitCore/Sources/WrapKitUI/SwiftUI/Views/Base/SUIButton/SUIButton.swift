//
//  SUIButton.swift
//  WrapKit
//
//  Created by Urmatbek Marat Uulu on 15/4/26.
//

import Foundation
import SwiftUI

public struct SUIButton: View {
    @StateObject var stateModel: SUIButtonStateModel
    let pressAnimations: Set<PressAnimation>
    let disabledTitleOpacity: Double
    
    public init(
        adapter: ButtonOutputSwiftUIAdapter,
        loadingAdapter: LoadingOutputSwiftUIAdapter? = nil,
        pressAnimations: Set<PressAnimation> = [],
        disabledTitleOpacity: Double = 0.5
    ) {
        _stateModel = .init(wrappedValue: .init(adapter: adapter, loadingAdapter: loadingAdapter))
        self.pressAnimations = pressAnimations
        self.disabledTitleOpacity = disabledTitleOpacity
    }
    
    @ViewBuilder
    public var body: some View {
        if !stateModel.isHidden {
            SUIButtonView(
                model: stateModel.presentable,
                onPress: stateModel.presentable.onPress.map { _ in
                    { [stateModel] in stateModel.presentable.onPress?() }
                },
                isEnabled: stateModel.isEnabled,
                isLoading: stateModel.isLoading,
                pressAnimations: pressAnimations,
                disabledTitleOpacity: disabledTitleOpacity
            )
        }
    }
}

public struct SUIButtonView: View {
    let model: ButtonPresentableModel
    let onPress: (() -> Void)?
    let isEnabled: Bool
    let isLoading: Bool
    let pressAnimations: Set<PressAnimation>
    let disabledTitleOpacity: Double
    let fillsAvailableWidth: Bool
    let fillsAvailableHeight: Bool
    let contentInsets: SwiftUI.EdgeInsets
    let allowsGlassEffect: Bool
    
    @State private var isPressed: Bool = false
    @State private var isGlassPressed: Bool = false
    @Environment(\.self) private var environment
    
    public init(
        model: ButtonPresentableModel,
        onPress: (() -> Void)? = nil,
        isEnabled: Bool,
        isLoading: Bool = false,
        pressAnimations: Set<PressAnimation> = [],
        fillsAvailableWidth: Bool = true,
        fillsAvailableHeight: Bool = true,
        contentInsets: SwiftUI.EdgeInsets = .init(),
        disabledTitleOpacity: Double = 0.5,
        allowsGlassEffect: Bool = true
    ) {
        self.model = model
        self.onPress = onPress
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.pressAnimations = pressAnimations
        self.disabledTitleOpacity = disabledTitleOpacity
        self.fillsAvailableWidth = fillsAvailableWidth
        self.fillsAvailableHeight = fillsAvailableHeight
        self.contentInsets = contentInsets
        self.allowsGlassEffect = allowsGlassEffect
    }
    
    @ViewBuilder
    public var body: some View {
        if let glassConfiguration = renderedGlassConfiguration {
            glassButton(configuration: glassConfiguration)
        } else {
            legacyButton
        }
    }

    private var legacyButton: some View {
        baseButton
            .buttonStyle(PressableButtonStyle(isPressed: $isPressed, pressAnimations: pressAnimations))
    }

    @ViewBuilder
    private func glassButton(configuration: ButtonStyle.GlassConfiguration) -> some View {
        baseButton
            .wrapKitGlassButtonStyle(
                configuration,
                tint: glassTintColor,
                backgroundColor: glassTintColor,
                cornerStyle: buttonCornerStyle
            )
            .frame(height: model.height)
            .scaleEffect(
                pressAnimations.contains(.shrink) && isGlassPressed ? 0.95 : 1
            )
            .animation(
                .spring(response: 0.4, dampingFraction: 0.4, blendDuration: 0),
                value: isGlassPressed
            )
            #if !os(tvOS)
            // Track press/release only; the native Button owns activation and scroll cancellation.
            .onLongPressGesture(
                minimumDuration: .infinity,
                maximumDistance: 10,
                pressing: { isGlassPressed = $0 && isEnabled && onPress != nil },
                perform: {}
            )
            #endif
            .overlay(borderView)
            .onChange(of: isEnabled && onPress != nil) { canPress in
                if !canPress { isGlassPressed = false }
            }
            .onDisappear { isGlassPressed = false }
    }

    private var baseButton: some View {
        SwiftUI.Button(
            action: { onPress?() },
            label: { buttonLabel }
        )
        .disabled(!isEnabled)
        .allowsHitTesting(onPress != nil && isEnabled)
        .if(onPress == nil) { view in
            view
                .accessibilityRemoveTraits(.isButton)
                .accessibilityAddTraits(.isStaticText)
        }
        .ifLet(model.accessibilityIdentifier) { view, identifier in
            view.accessibilityIdentifier(identifier)
        }
        .ifLet(model.accessibility?.label) { view, label in
            view.accessibilityLabel(Text(label))
        }
        .ifLet(model.accessibility?.hint) { view, hint in
            view.accessibilityHint(Text(hint))
        }
        .if(!isEnabled) { view in
            view.compositingGroup().opacity(0.5)
        }
    }

    @ViewBuilder
    private var buttonLabel: some View {
        if renderedGlassConfiguration != nil {
            // Native glass owns its content insets; the requested height belongs to the styled button.
            decoratedButtonLabel(fillsAvailableHeight: model.height != nil || fillsAvailableHeight)
        } else if let requestedHeight = model.height {
            decoratedButtonLabel(height: requestedHeight)
        } else {
            decoratedButtonLabel(fillsAvailableHeight: fillsAvailableHeight)
        }
    }

    private var buttonLabelContent: some View {
        ZStack {
            legacySpacedContent
                .opacity(isLoading ? 0 : 1)

            if isLoading {
                SUICircleStrokeSpin(
                    color: SwiftUIColor(model.style?.loadingIndicatorColor ?? .red),
                    size: CGSize(width: 30, height: 30)
                )
            }
        }
        .padding(model.contentInset?.asSUIEdgeInsets ?? contentInsets)
    }

    @ViewBuilder
    private var legacySpacedContent: some View {
        let content = HStack(spacing: model.spacing ?? 0) {
            if let image = model.image {
                SwiftUIImage(image: image)
                    .renderingMode(model.style?.imageTintColor == nil ? image.swiftUIRenderingMode : .template)
                    .foregroundColor(model.style?.imageTintColor.map(SwiftUIColor.init)
                        ?? (usesLiquidGlassConfiguration ? titleColor : .accentColor))
            }
            if let title = model.title {
                Text(title.removingPercentEncoding ?? title)
                    .font(titleFont)
                    .foregroundColor(titleColor)
                    .opacity(isEnabled ? 1 : disabledTitleOpacity)
                    // Prevents iOS 26 from dropping the text layer after a height update.
                    .background(SwiftUIColor(.clear))
            }
        }

        if usesLiquidGlassConfiguration || (model.spacing ?? 0) == 0 {
            content
        } else if model.image != nil, model.title != nil {
            content.padding(.trailing, model.spacing ?? 0)
        } else if model.image != nil {
            content.padding(.trailing, (model.spacing ?? 0) * 2)
        } else if model.title != nil {
            content.padding(.horizontal, model.spacing ?? 0)
        } else {
            content.padding(.trailing, (model.spacing ?? 0) * 2)
        }
    }

    private func decoratedButtonLabel(
        height: CGFloat? = nil,
        fillsAvailableHeight: Bool = false
    ) -> some View {
        buttonLabelContent
            .frame(
                maxWidth: fillsAvailableWidth ? .infinity : nil,
                maxHeight: fillsAvailableHeight ? .infinity : nil
            )
            .frame(width: model.width, height: height)
            .background {
                if renderedGlassConfiguration == nil {
                    backgroundView
                }
            }
            .clipShape(SUIButtonCornerShape(style: buttonCornerStyle))
            .overlay {
                if renderedGlassConfiguration == nil {
                    borderView
                }
            }
    }

    private var isLiquidGlassAvailable: Bool {
        allowsGlassEffect && isAvailableOS26 && isLiquidGlassEnabled
    }

    private var usesLiquidGlassConfiguration: Bool {
        isLiquidGlassAvailable && model.style?.glassConfiguration != nil
    }

    private var renderedGlassConfiguration: ButtonStyle.GlassConfiguration? {
        guard isLiquidGlassAvailable, let configuration = model.style?.glassConfiguration else {
            return nil
        }
        guard configuration == .glass, let backgroundColor = model.style?.backgroundColor else {
            return configuration
        }
        if #available(iOS 17, macOS 14, tvOS 17, watchOS 10, *) {
            guard SwiftUIColor(backgroundColor).resolve(in: environment).opacity > 0 else {
                return configuration
            }
            // Regular SwiftUI glass ignores an explicit fill; disabled prominent glass removes it.
            return isEnabled ? .prominentGlass : nil
        }
        return configuration
    }

    private var buttonCornerStyle: CornerStyle {
        model.style?.cornerStyle ?? .fixed(ButtonStyle.defaultCornerRadius)
    }

    private var glassTintColor: SwiftUIColor? {
        let color = effectiveIsPressed
            ? model.style?.pressedColor ?? model.style?.backgroundColor
            : model.style?.backgroundColor
        return color.map(SwiftUIColor.init)
    }

    private var titleColor: SwiftUIColor? {
        let color = effectiveIsPressed
            ? model.style?.pressedTintColor ?? model.style?.titleColor ?? .white
            : model.style?.titleColor ?? .white
        return SwiftUIColor(color)
    }

    private var titleFont: SwiftUIFont {
        SwiftUIFont(model.style?.font ?? .systemFont(ofSize: 18))
    }

    @ViewBuilder
    private var backgroundView: some View {
        if effectiveIsPressed, let pressedColor = model.style?.pressedColor {
            SwiftUIColor(pressedColor)
        } else {
            switch model.style?.backgroundStyle {
            case .solid(let color):
                SwiftUIColor(color ?? .clear)
            case .gradient(let gradient):
                LinearGradient(
                    colors: gradient.colors.map(SwiftUIColor.init),
                    startPoint: UnitPoint(x: gradient.startPoint.x, y: gradient.startPoint.y),
                    endPoint: UnitPoint(x: gradient.endPoint.x, y: gradient.endPoint.y)
                )
            case .none:
                SwiftUIColor(model.style?.backgroundColor ?? .clear)
            }
        }
    }

    private var effectiveIsPressed: Bool {
        usesLiquidGlassConfiguration ? isGlassPressed : isPressed
    }
    
    @ViewBuilder
    private var borderView: some View {
        if let borderColor = model.style?.borderColor,
           (model.style?.borderWidth ?? 0) > 0 {
            SUIButtonCornerShape(style: buttonCornerStyle)
                .strokeBorder(SwiftUIColor(borderColor), lineWidth: model.style?.borderWidth ?? 0)
        }
    }
}

private struct SUIButtonCornerShape: InsettableShape {
    let style: CornerStyle
    private var insetAmount: CGFloat = 0

    init(style: CornerStyle) {
        self.style = style
    }

    func path(in rect: CGRect) -> Path {
        switch style {
        case .automatic:
            return continuousRoundedRectangle(
                radius: min(rect.width, rect.height) / 2,
                in: rect
            )
        case .fixed(let radius):
            return continuousRoundedRectangle(radius: radius, in: rect)
        case .corners, .none:
            return SUICornerShape(style: style)
                .inset(by: insetAmount)
                .path(in: rect)
        }
    }

    func inset(by amount: CGFloat) -> SUIButtonCornerShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    private func continuousRoundedRectangle(radius: CGFloat, in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .inset(by: insetAmount)
            .path(in: rect)
    }
}

private struct PressableButtonStyle: SwiftUI.ButtonStyle {
    @Binding var isPressed: Bool
    let pressAnimations: Set<PressAnimation>
    
    func makeBody(configuration: SwiftUI.ButtonStyleConfiguration) -> some View {
        configuration.label
            .scaleEffect(
                pressAnimations.contains(.shrink) && configuration.isPressed ? 0.95 : 1.0
            )
            .animation(
                SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.4, blendDuration: 0),
                value: configuration.isPressed
            )
            .onChange(of: configuration.isPressed) { newValue in
                isPressed = newValue
            }
    }
}
