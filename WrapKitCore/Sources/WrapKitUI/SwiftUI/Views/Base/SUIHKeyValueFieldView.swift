//
//  SUIHKeyValueFieldView.swift
//  WrapKit
//

import Foundation

#if canImport(SwiftUI)
import SwiftUI

public struct SUIHKeyValueFieldView: View {
    @StateObject private var stateModel: SUIKeyValueFieldViewStateModel

    private let backgroundColor: Color
    private let keyFont: Font
    private let keyTextColor: Color
    private let valueFont: Font
    private let valueTextColor: Color
    private let spacing: CGFloat
    private let contentInsets: EdgeInsets
    private let keyLineLimit: Int?
    private let valueLineLimit: Int?
    private let keyMinimumScaleFactor: CGFloat
    private let valueMinimumScaleFactor: CGFloat

    public init(
        adapter: KeyValueFieldViewOutputSwiftUIAdapter,
        backgroundColor: Color = .clear,
        keyFont: Font = .systemFont(ofSize: 11),
        keyTextColor: Color = .black,
        valueFont: Font = .systemFont(ofSize: 16),
        valueTextColor: Color = .black,
        spacing: CGFloat = 4,
        contentInsets: EdgeInsets = .zero,
        keyLineLimit: Int? = 1,
        valueLineLimit: Int? = 1,
        keyMinimumScaleFactor: CGFloat = 0.5,
        valueMinimumScaleFactor: CGFloat = 0.5,
        isHidden: Bool = false
    ) {
        _stateModel = .init(
            wrappedValue: .init(
                adapter: adapter,
                displaysBottomImage: true,
                isHidden: isHidden
            )
        )
        self.backgroundColor = backgroundColor
        self.keyFont = keyFont
        self.keyTextColor = keyTextColor
        self.valueFont = valueFont
        self.valueTextColor = valueTextColor
        self.spacing = spacing
        self.contentInsets = contentInsets
        self.keyLineLimit = keyLineLimit
        self.valueLineLimit = valueLineLimit
        self.keyMinimumScaleFactor = keyMinimumScaleFactor
        self.valueMinimumScaleFactor = valueMinimumScaleFactor
    }

    public var body: some View {
        if !isContentHidden {
            content
            .padding(contentInsets.asSUIEdgeInsets)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SwiftUIColor(backgroundColor))
        }
    }

    private var isContentHidden: Bool {
        stateModel.isHidden || (
            stateModel.keyTitleStateModel.isHidden
                && stateModel.valueTitleStateModel.isHidden
                && stateModel.isBottomImageSlotHidden
        )
    }

    @ViewBuilder
    private var content: some View {
        VStack(alignment: .leading, spacing: spacing) {
            if stateModel.keyTitle != nil || stateModel.valueTitle != nil {
                textContent
            }
            if stateModel.bottomImage != nil {
                bottomImageView
            }
        }
    }

    @ViewBuilder
    private var textContent: some View {
        switch (stateModel.keyTitle, stateModel.valueTitle) {
        case (.some, .some):
            HStack(alignment: .center, spacing: spacing) {
                label(
                    stateModel.keyTitleStateModel,
                    font: keyFont,
                    textColor: keyTextColor,
                    textAlignment: .left,
                    lineLimit: keyLineLimit,
                    minimumScaleFactor: keyMinimumScaleFactor
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                label(
                    stateModel.valueTitleStateModel,
                    font: valueFont,
                    textColor: valueTextColor,
                    textAlignment: .right,
                    lineLimit: valueLineLimit,
                    minimumScaleFactor: valueMinimumScaleFactor
                )
                .fixedSize(horizontal: true, vertical: true)
            }

        case (.some, .none):
            label(
                stateModel.keyTitleStateModel,
                font: keyFont,
                textColor: keyTextColor,
                textAlignment: .left,
                lineLimit: keyLineLimit,
                minimumScaleFactor: keyMinimumScaleFactor
            )
            .frame(maxWidth: .infinity, alignment: .leading)

        case (.none, .some):
            label(
                stateModel.valueTitleStateModel,
                font: valueFont,
                textColor: valueTextColor,
                textAlignment: .right,
                lineLimit: valueLineLimit,
                minimumScaleFactor: valueMinimumScaleFactor
            )
            .fixedSize(horizontal: true, vertical: true)
            .frame(maxWidth: .infinity, alignment: .trailing)

        case (.none, .none):
            SwiftUICore.EmptyView()
        }
    }

    private var bottomImageView: some View {
        HStack(spacing: 0) {
            SUIImageView(adapter: stateModel.bottomImageAdapter)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func label(
        _ stateModel: SUILabelStateModel,
        font: Font,
        textColor: Color,
        textAlignment: TextAlignment,
        lineLimit: Int?,
        minimumScaleFactor: CGFloat
    ) -> some View {
        SUIOutputLabel(
            stateModel: stateModel,
            font: font,
            textColor: textColor,
            textAlignment: textAlignment
        )
        .lineLimit(lineLimit)
        .minimumScaleFactor(minimumScaleFactor)
    }
}

#endif
