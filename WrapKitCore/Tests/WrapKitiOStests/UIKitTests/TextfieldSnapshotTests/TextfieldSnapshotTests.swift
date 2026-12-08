//
//  TextfieldSnapshotTests.swift
//  WrapKitTests
//
//  Created by sunflow on 10/11/25.
//

import Foundation
@testable import WrapKit
import WrapKitTestUtils
import XCTest

final class TextfieldSnapshotTests: XCTestCase {
    func test_chunkedField_modelIdentifierReachesEditableInputOnRedisplay() {
        let (textField, _) = makeSUT()
        let sut = ChunkedTextField(count: 6, appearance: textField.appearance)

        sut.display(model: .init(accessibilityIdentifier: "otp.initial", text: "123456"))

        XCTAssertEqual(sut.input.accessibilityIdentifier, "otp.initial")
        XCTAssertEqual(sut.otpText, "123456")

        sut.display(model: .init(accessibilityIdentifier: "otp.reused", text: ""))

        XCTAssertEqual(sut.input.accessibilityIdentifier, "otp.reused")
        XCTAssertEqual(sut.otpText, "")
        XCTAssertNil(sut.accessibilityIdentifier, "Only the editable input exposes the field identifier")
    }

    func test_Textfield_default_state() {
        let snapshotName = "TEXTFIELD_DEFAULT_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_default_state() {
        let snapshotName = "TEXTFIELD_DEFAULT_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE.")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_default_isHidden() {
        let snapshotName = "TEXTFIELD_DEFAULT_ISHIDDEN"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE")
        sut.display(isHidden: true)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_default_isHidden() {
        let snapshotName = "TEXTFIELD_DEFAULT_ISHIDDEN"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE")
        sut.display(isHidden: false)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_TextView_clearButtonActive() {
        let snapshotName = "TEXTVIEW_CLEABUTTONACTIVE"
        
        // GIVEN
        let clearButton = makeIcon(systemName: "star.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        
        // WHEN
        sut.display(text: "Clear button")
        sut.display(isClearButtonActive: true)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_TextView_clearButtonActive() {
        let snapshotName = "TEXTVIEW_CLEABUTTONACTIVE"
        
        // GIVEN
        let clearButton = makeIcon(systemName: "star.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        
        // WHEN
        sut.display(text: "Clear button.")
        sut.display(isClearButtonActive: true)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }

    // MARK: - Clear button after programmatic text
    func test_Textfield_clearButton_visibleAfterDisplayModelWithMaskedText() {
        let snapshotName = "TEXTFIELD_CLEAR_BUTTON_MASKED_TEXT_FROM_MODEL"

        // GIVEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))

        // WHEN
        sut.display(model: .init(text: "123456", mask: .init(mask: mask, maskColor: .lightGray)))

        // THEN - должно показать: +7 123 456 и clear-кнопку
        XCTAssertFalse(clearButton.isHidden)
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }

    func test_Textfield_clearButton_hiddenAfterRedisplayWithEmptyText() {
        let snapshotName = "TEXTFIELD_CLEAR_BUTTON_HIDDEN_AFTER_EMPTY_REDISPLAY"

        // GIVEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        sut.display(model: .init(text: "123456", mask: .init(mask: mask, maskColor: .lightGray)))
        XCTAssertFalse(clearButton.isHidden, "Precondition: clear button is visible for non-empty text")

        // WHEN
        sut.display(model: .init(text: nil, mask: .init(mask: mask, maskColor: .lightGray)))

        // THEN - должно показать только маску +7 ### ### без clear-кнопки
        XCTAssertTrue(clearButton.isHidden)
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }

    // MARK: - Clear button on field locked for editing
    func test_Textfield_clearButton_hiddenWhenLockedAfterProgrammaticText() {
        let snapshotName = "TEXTFIELD_CLEAR_BUTTON_HIDDEN_WHEN_LOCKED"

        // GIVEN - презентер выставил текст, clear-кнопка видна
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        sut.display(model: .init(text: "123456", mask: .init(mask: mask, maskColor: .lightGray)))
        XCTAssertFalse(clearButton.isHidden, "Precondition: clear button is visible for non-empty text")

        // WHEN - презентер блокирует поле
        sut.display(isEnabledForEditing: false)

        // THEN - должно показать: +7 123 456 без clear-кнопки
        XCTAssertTrue(clearButton.isHidden)
        XCTAssertEqual(sut.maskedTextfieldDelegate?.onlySpecifiersIfMaskedText, "123456")
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }

    func test_Textfield_clearButton_appearsWhenLockedFieldIsUnlocked() {
        // GIVEN - поле заблокировано до установки текста
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, _) = makeSUT(trailingView: .clear(trailingView: clearButton))
        sut.display(isEnabledForEditing: false)

        // WHEN - в заблокированное поле приходит текст
        sut.display(model: .init(text: "123456", mask: .init(mask: mask, maskColor: .lightGray)))

        // THEN - clear-кнопки нет
        XCTAssertTrue(clearButton.isHidden, "Locked field must not show clear button")

        // WHEN - поле разблокировали
        sut.display(isEnabledForEditing: true)

        // THEN - clear-кнопка появилась
        XCTAssertFalse(clearButton.isHidden)
    }

    func test_Textfield_clearButtonTap_keepsTextOfLockedField() {
        // GIVEN - заблокированное поле с текстом, презентер принудительно показал clear-кнопку
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        let clearIcon = ImageView(image: UIImage(systemName: "xmark.circle.fill"), tintColor: .systemGray)
        let clearButton = clearIcon.wrappedInView()
        let (sut, _) = makeSUT(trailingView: .clear(trailingView: clearButton))
        var changedTexts = [String?]()
        sut.display(model: .init(
            text: "123456",
            mask: .init(mask: mask, maskColor: .lightGray),
            isEnabledForEditing: false,
            didChangeText: [{ changedTexts.append($0) }]
        ))
        sut.display(trailingViewIsHidden: false)
        XCTAssertNotNil(clearIcon.onPress, "Precondition: clear action is attached to the icon")

        // WHEN - пользователь нажимает clear-кнопку
        clearIcon.onPress?()

        // THEN - текст на месте, изменение текста не отправлено
        XCTAssertEqual(sut.maskedTextfieldDelegate?.onlySpecifiersIfMaskedText, "123456")
        XCTAssertTrue(changedTexts.isEmpty)
        XCTAssertFalse(clearButton.isHidden)
    }

    // MARK: - VoiceOver Clear only for .clear trailing view
    func test_Textfield_customTrailingView_voiceOverReachesOwnButtonInsteadOfClear() {
        // GIVEN - поле пароля с .custom-кнопкой «глазок» и введённым текстом
        let eyeIcon = ImageView(image: UIImage(systemName: "eye"), tintColor: .systemGray)
        eyeIcon.accessibilityLabel = "Show password"
        var eyePressCount = 0
        eyeIcon.onPress = { eyePressCount += 1 }
        let eyeButton = eyeIcon.wrappedInView()
        let (sut, container) = makeSUT(trailingView: .custom(trailingView: eyeButton))
        // поле в окне, как в приложении: без окна hit test не пересчитывает координаты
        let window = UIWindow(frame: container.bounds)
        window.addSubview(container)
        defer { container.removeFromSuperview() }
        sut.display(text: "secret")
        container.layoutIfNeeded()

        // WHEN - VoiceOver собирает элементы поля
        let elements = (0..<sut.accessibilityElementCount()).compactMap { sut.accessibilityElement(at: $0) as? UIAccessibilityElement }
        let eyeElement = elements.first { $0.accessibilityLabel == "Show password" }

        // THEN - «Clear» нет, кнопка доступна как она сама, в том числе при ощупывании
        XCTAssertFalse(elements.contains { $0.accessibilityLabel == "Clear" })
        XCTAssertNotNil(eyeElement)
        if #available(iOS 18.0, *) {
            let eyeCenter = sut.convert(CGPoint(x: eyeButton.bounds.midX, y: eyeButton.bounds.midY), from: eyeButton)
            let touched = sut.accessibilityHitTest(eyeCenter, event: nil) as? UIAccessibilityElement
            XCTAssertEqual(touched?.accessibilityLabel, "Show password")
        }

        // WHEN - двойной тап по кнопке
        _ = eyeElement?.accessibilityActivate()

        // THEN - сработало действие кнопки, текст и кнопка на месте
        XCTAssertEqual(eyePressCount, 1)
        XCTAssertEqual(sut.text, "secret")
        XCTAssertFalse(eyeButton.isHidden)
    }

    func test_Textfield_customTrailingView_voiceOverClearActionUnavailable() {
        // GIVEN - поле с .custom-кнопкой и введённым текстом
        let eyeButton = makeIcon(systemName: "eye")
        let (sut, _) = makeSUT(trailingView: .custom(trailingView: eyeButton))
        sut.display(text: "secret")

        // THEN - ротор VoiceOver не предлагает «Clear»
        XCTAssertFalse(sut.isClearActionAvailable)

        // WHEN - действие «Clear» всё же вызвано
        let didClear = sut.a11yClear()

        // THEN - текст и кнопка на месте
        XCTAssertFalse(didClear)
        XCTAssertEqual(sut.text, "secret")
        XCTAssertFalse(eyeButton.isHidden)
    }

    func test_Textfield_clearTrailingView_voiceOverClearErasesText() {
        // GIVEN - поле с clear-кнопкой и текстом
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        // поле в окне, как в приложении: без окна hit test не пересчитывает координаты
        let window = UIWindow(frame: container.bounds)
        window.addSubview(container)
        defer { container.removeFromSuperview() }
        sut.display(text: "123456")
        container.layoutIfNeeded()
        XCTAssertFalse(clearButton.isHidden, "Precondition: clear button is visible for non-empty text")

        // WHEN - VoiceOver собирает элементы поля
        let elements = (0..<sut.accessibilityElementCount()).compactMap { sut.accessibilityElement(at: $0) as? UIAccessibilityElement }
        let clearElement = elements.first { $0.accessibilityLabel == "Clear" }

        // THEN - «Clear» есть среди элементов и в роторе, ощупывание крестика находит «Clear»
        XCTAssertNotNil(clearElement)
        XCTAssertTrue(sut.isClearActionAvailable)
        if #available(iOS 18.0, *) {
            let clearCenter = sut.convert(CGPoint(x: clearButton.bounds.midX, y: clearButton.bounds.midY), from: clearButton)
            let touched = sut.accessibilityHitTest(clearCenter, event: nil) as? UIAccessibilityElement
            XCTAssertEqual(touched?.accessibilityLabel, "Clear")
        }

        // WHEN - двойной тап по «Clear»
        _ = clearElement?.accessibilityActivate()

        // THEN - текст стёрт, крестик спрятан
        XCTAssertEqual(sut.text, "")
        XCTAssertTrue(clearButton.isHidden)
    }

    func test_Textfield_clearTrailingView_voiceOverClearKeepsTextOfNonInteractiveField() {
        // GIVEN - поле с clear-кнопкой и текстом, VoiceOver уже нашёл «Clear»
        let clearButton = makeIcon(systemName: "xmark.circle.fill")
        let (sut, container) = makeSUT(trailingView: .clear(trailingView: clearButton))
        // поле в окне, как в приложении: без окна hit test не пересчитывает координаты
        let window = UIWindow(frame: container.bounds)
        window.addSubview(container)
        defer { container.removeFromSuperview() }
        sut.display(text: "123456")
        container.layoutIfNeeded()
        let elements = (0..<sut.accessibilityElementCount()).compactMap { sut.accessibilityElement(at: $0) as? UIAccessibilityElement }
        let clearElement = elements.first { $0.accessibilityLabel == "Clear" }
        XCTAssertNotNil(clearElement, "Precondition: VoiceOver offers Clear")

        // WHEN - презентер делает поле неинтерактивным
        sut.display(isUserInteractionEnabled: false)

        // THEN - ощупывание крестика не находит «Clear»
        if #available(iOS 18.0, *) {
            let clearCenter = sut.convert(CGPoint(x: clearButton.bounds.midX, y: clearButton.bounds.midY), from: clearButton)
            let touched = sut.accessibilityHitTest(clearCenter, event: nil) as? UIAccessibilityElement
            XCTAssertNotEqual(touched?.accessibilityLabel, "Clear")
        }

        // WHEN - двойной тап по найденному ранее «Clear»
        _ = clearElement?.accessibilityActivate()

        // THEN - текст на месте
        XCTAssertEqual(sut.text, "123456")
    }

    // MARK: - display(trailingSymbol:) tests
    func test_Textfield_trailing_symbol_with_mask() {
        let snapshotName = "TEXTFIELD_TRAILING_SYMBOL"
        
        // GIVEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        let (sut, container) = makeSUT()
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        // WHEN
        sut.simulateUserTyping("123")
        sut.display(trailingSymbol: " (Mobile)") // ← Добавляем суффикс
        
        // THEN - должно показать: +7 123 (Mobile)
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_trailing_symbol_with_mask() {
        let snapshotName = "TEXTFIELD_TRAILING_SYMBOL"
        
        // GIVEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        let (sut, container) = makeSUT()
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        // WHEN
        sut.simulateUserTyping("123")
        sut.display(trailingSymbol: " (Mobile.)")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_trailing_symbol_currency() {
        let snapshotName = "TEXTFIELD_CURRENCY_SYMBOL"
        
        // GIVEN
        let mask = Mask(format: [
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        let (sut, container) = makeSUT()
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        // WHEN
        sut.simulateUserTyping("1500")
        sut.display(trailingSymbol: " USD")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_trailing_symbol_currency() {
        let snapshotName = "TEXTFIELD_CURRENCY_SYMBOL"
        
        // GIVEN
        let mask = Mask(format: [
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        let (sut, container) = makeSUT()
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        // WHEN
        sut.simulateUserTyping("1500")
        sut.display(trailingSymbol: " USD.")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_default_onPress() {
        let snapshotName = "TEXTFIELD_DEFAULT_ONPRESS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE")
        sut.display(onPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .red
        })
        
        sut.onPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_default_onPress() {
        let snapshotName = "TEXTFIELD_DEFAULT_ONPRESS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "DEFAULT STATE")
        sut.display(onPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .systemRed
        })
        
        sut.onPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_onPaste() {
        let snapshotName = "TEXTFIELD_ONPASTE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        let exp = expectation(description: "Wait for completion")
        
        // WHEN
        let text: String? = "Text to paste"
        
        sut.display(onPaste: { [weak sut]  text in
            sut?.display(text: text)
            exp.fulfill()
        })
        
        sut.onPaste?(text)
        
        wait(for: [exp], timeout: 1.0)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_onPaste() {
        let snapshotName = "TEXTFIELD_ONPASTE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        let exp = expectation(description: "Wait for completion")
        
        // WHEN
        let text: String? = "Text to paste."
        
        sut.display(onPaste: { [weak sut]  text in
            sut?.display(text: text)
            exp.fulfill()
        })
        
        sut.onPaste?(text)
        
        wait(for: [exp], timeout: 1.0)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_onTapBackspace() {
        let snapshotName = "TEXTFIELD_ONTAPBACKSPACE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        let exp = expectation(description: "Wait for completion")
        
        // WHEN
        sut.display(text: "Text to delete")
        sut.display(onTapBackspace: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .red
            exp.fulfill()
        })
        
        sut.deleteBackward()
        
        wait(for: [exp], timeout: 1.0)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_onTapBackspace() {
        let snapshotName = "TEXTFIELD_ONTAPBACKSPACE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        let exp = expectation(description: "Wait for completion")
        
        // WHEN
        sut.display(text: "Text to delete.")
        sut.display(onTapBackspace: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .red
            exp.fulfill()
        })
        
        sut.deleteBackward()
        
        wait(for: [exp], timeout: 1.0)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    // MARK: - leadin, trailing view tests
    func test_Textfield_leadingView() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_leadingView() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "mmagnifyingglass.circle.fill")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_leadingView_isHidden() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW_ISHIDDEN"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(leadingViewIsHidden: true)
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_leadingView_isHidden() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW_ISHIDDEN"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(leadingViewIsHidden: false)
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_trailingView_isHidden() {
        let snapshotName = "TEXTFIELD_TRAILINGVIEW_ISHIDDEN"
        
        // GIVEN
        let trailingView = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingView),
        )
        
        // WHEN
        sut.display(trailingViewIsHidden: true)
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_trailingView_isHidden() {
        let snapshotName = "TEXTFIELD_TRAILINGVIEW_ISHIDDEN"
        
        // GIVEN
        let trailingView = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingView),
        )
        
        // WHEN
        sut.display(trailingViewIsHidden: false)
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_trailingView() {
        let snapshotName = "TEXTFIELD_TRAILINGVIEW"
        
        // GIVEN
        let trailingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingIcon),
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_trailingView() {
        let snapshotName = "TEXTFIELD_TRAILINGVIEW"
        
        // GIVEN
        let trailingIcon = makeIcon(systemName: "magnifyingglass.circle.fill")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingIcon),
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_leadingView_onPress() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW_ONPRESS"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        sut.display(leadingViewOnPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .red
        })
            
        sut.leadingViewOnPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_leadingView_onPress() {
        let snapshotName = "TEXTFIELD_LEADINGVIEW_ONPRESS"
        
        // GIVEN
        let leadingIcon = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            leadingView: leadingIcon,
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        sut.display(leadingViewOnPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .systemRed
        })
            
        sut.leadingViewOnPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_trailingView_onPress() {
        let snapshotName = "TEXTFIELD_TRAILING_ONPRESS"
        
        // GIVEN
        let trailingView = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingView),
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        sut.display(trailingViewOnPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .red
        })
            
        sut.trailingViewOnPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_trailingView_onPress() {
        let snapshotName = "TEXTFIELD_TRAILING_ONPRESS"
        
        // GIVEN
        let trailingView = makeIcon(systemName: "magnifyingglass")
        
        let (sut, container) = makeSUT(
            trailingView: .custom(trailingView: trailingView),
        )
        
        // WHEN
        sut.display(text: "Search query")
        
        sut.display(trailingViewOnPress: { [weak sut] in
            sut?.appearance.colors.deselectedBackgroundColor = .systemRed
        })
            
        sut.trailingViewOnPress?()
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    // MARK: - disply(isSecureTextEntry:) tests
    func test_Textfield_isSecureText_false_text() {
        let snapshotName = "TEXTFIELD_ISSECURETEXT_FALSE_TEXT"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "MyPassword123")
        sut.display(isSecureTextEntry: false)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_isSecureText_false_text() {
        let snapshotName = "TEXTFIELD_ISSECURETEXT_FALSE_TEXT"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "MyPassword123")
        sut.display(isSecureTextEntry: true)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_isSecureText_true_text() {
        let snapshotName = "TEXTFIELD_ISSECURETEXT_TRUE_TEXT"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "MyPassword123")
        sut.display(isSecureTextEntry: true)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_isSecureText_true_text() {
        let snapshotName = "TEXTFIELD_ISSECURETEXT_TRUE_TEXT"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "MyPassword123")
        sut.display(isSecureTextEntry: false)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    // MARK: - display(isValid:) tests
    func test_Textfield_invalid_state() {
        let snapshotName = "TEXTFIELD_INVALID_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "Invalid input")
        sut.display(isValid: false)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_invalid_state() {
        let snapshotName = "TEXTFIELD_INVALID_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "Invalid input")
        sut.display(isValid: true)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_valid_state() {
        let snapshotName = "TEXTFIELD_VALID_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "Valid input")
        sut.display(isValid: true)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_valid_state() {
        let snapshotName = "TEXTFIELD_VALID_STATE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(text: "Valid input")
        sut.display(isValid: false)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    // MARK: - display(mask:) tests
    func test_Textfield_mask_as_placeholder() {
        let snapshotName = "TEXTFIELD_MASK_PLACEHOLDER"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("H"),
            .literal("E"),
            .literal("L"),
            .literal("L"),
            .literal("O")
        ])
        
        let result = mask.applied(to: "")
        sut.display(placeholder: result.input + result.maskToInput)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_mask_as_placeholder() {
        let snapshotName = "TEXTFIELD_MASK_PLACEHOLDER"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("H"),
            .literal("E"),
            .literal("L"),
            .literal("L"),
            .literal("o")
        ])
        
        let result = mask.applied(to: "")
        sut.display(placeholder: result.input + result.maskToInput)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_invalid_with_placeholder() {
        let snapshotName = "TEXTFIELD_INVALID_PLACEHOLDER"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(placeholder: "Enter valid email")
        sut.display(isValid: false)
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_invalid_with_placeholder() {
        let snapshotName = "TEXTFIELD_INVALID_PLACEHOLDER"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        sut.display(placeholder: "Enter valid email.")
        sut.display(isValid: false)
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_phone_mask_partial() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_PARTIAL"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        sut.simulateUserTyping("123")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_phone_mask_partial() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_PARTIAL"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("8"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        sut.simulateUserTyping("123")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_phone_mask_full() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_FULL"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        sut.simulateUserTyping("1234567890")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_phone_mask_full() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_FULL"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("8"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        
        sut.simulateUserTyping("1234567890")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_phone_mask_empty() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_EMPTY"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        sut.simulateUserTyping("")
        sut.display(placeholder: "Enter phone number")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_phone_mask_empty() {
        let snapshotName = "TEXTFIELD_PHONE_MASK_EMPTY"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("+"),
            .literal("7"),
            .literal(" "),
            .literal("("),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(")"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .lightGray))
        sut.simulateUserTyping("123")
        sut.display(placeholder: "Enter phone number")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_credit_card_mask() {
        let snapshotName = "TEXTFIELD_CARD_MASK"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        let mask = Mask(format: [
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        sut.simulateUserTyping("12345678")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_credit_card_mask() {
        let snapshotName = "TEXTFIELD_CARD_MASK"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        let mask = Mask(format: [
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        sut.simulateUserTyping("22345678")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_date_mask() {
        let snapshotName = "TEXTFIELD_DATE_MASK"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .specifier(placeholder: "D", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "D", allowedCharacters: .decimalDigits),
            .literal("/"),
            .specifier(placeholder: "M", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "M", allowedCharacters: .decimalDigits),
            .literal("/"),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray3))
        
        sut.simulateUserTyping("1512")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_date_mask() {
        let snapshotName = "TEXTFIELD_DATE_MASK"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .specifier(placeholder: "D", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "D", allowedCharacters: .decimalDigits),
            .literal("/"),
            .specifier(placeholder: "M", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "M", allowedCharacters: .decimalDigits),
            .literal("/"),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "Y", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray3))
        
        sut.simulateUserTyping("1612")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_mask_with_color() {
        let snapshotName = "TEXTFIELD_MASK_BLUE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("C"),
            .literal("O"),
            .literal("D"),
            .literal("E"),
            .literal(":"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .blue))
        
        sut.simulateUserTyping("12")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_fail_Textfield_mask_with_color() {
        let snapshotName = "TEXTFIELD_MASK_BLUE"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN
        let mask = Mask(format: [
            .literal("C"),
            .literal("O"),
            .literal("D"),
            .literal("E"),
            .literal(":"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemBlue))
        
        sut.simulateUserTyping("12")
        
        // THEN
        if #available(iOS 26, *) {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assertFail(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_textfield_emoji() {
        // GIVEN
        let (sut, container) = makeSUT()
        let snapshotName = "TEXTFIELD_EMOJI_STATE"
        
        // WHEN
        sut.display(model: .init(text: "it's fine 🙂"))
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_textfield_utfLikeText() {
        // GIVEN
        let (sut, container) = makeSUT()
        let snapshotName = "TEXTFIELD_FAKE_EMOJI_STATE"
        
        // WHEN
        sut.display(model: .init(text: "Saima 500+O!TV- SALE 30%_850"))
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_mask_with_initial_literals_and_user_input() {
        let snapshotName = "TEXTFIELD_MASK_INITIAL_LITERALS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN - маска с начальными литералами типа "+7 "
        let mask = Mask(format: [
            .literal("+"),
            .literal("9"),
            .literal("9"),
            .literal("6"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal("-"),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        // Вводим "98765" - маска должна правильно обработать и показать "+996 987-65"
        sut.simulateUserTyping("98765")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_mask_with_literals_and_literals_user_input() {
        let snapshotName = "TEXTFIELD_MASK_CONSIDERS_LITERALS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        // WHEN - маска с начальными литералами типа "+7 "
        let mask = Mask(format: [
            .literal("+"),
            .literal("9"),
            .literal("9"),
            .literal("6"),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        // Вводим "996553113555" - маска должна правильно обработать и показать "+996 553 113 555"
        sut.simulateUserTyping("996553113555")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_mask_with_literals_and_complex_literals_user_input() {
        let snapshotName = "TEXTFIELD_MASK_CONSIDERS_COMPLEXT_LITERALS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        let mask = Mask(format: [
            .literal("+"),
            .literal("9"),
            .literal("9"),
            .literal("6"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        sut.simulateUserTyping("996553113555")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
    
    func test_Textfield_mask_with_literals_and_almost_complex_literals_user_input() {
        let snapshotName = "TEXTFIELD_MASK_CONSIDERS_ALMOST_COMPLEXT_LITERALS"
        
        // GIVEN
        let (sut, container) = makeSUT()
        
        let mask = Mask(format: [
            .literal("+"),
            .literal("9"),
            .literal("9"),
            .literal("6"),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .literal(" "),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits),
            .specifier(placeholder: "#", allowedCharacters: .decimalDigits)
        ])
        
        sut.display(mask: .init(mask: mask, maskColor: .systemGray))
        
        sut.simulateUserTyping("96553113555")
        
        // THEN
        if #available(iOS 26, *) {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS26_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS26_\(snapshotName)_DARK")
        } else {
            assert(snapshot: container.snapshot(for: .iPhone(style: .light)), named: "iOS18.5_\(snapshotName)_LIGHT")
            assert(snapshot: container.snapshot(for: .iPhone(style: .dark)), named: "iOS18.5_\(snapshotName)_DARK")
        }
    }
}

extension TextfieldSnapshotTests {
    func makeSUT(
        leadingView: ViewUIKit? = nil,
        trailingView: Textfield.TrailingViewStyle? = nil,
        file: StaticString = #file,
        line: UInt = #line
    ) -> (sut: Textfield, container: UIView) {
        
        let sut = Textfield(appearance:
                .init(
                    colors: .init(
                        textColor: .blue,
                        selectedBorderColor: .yellow,
                        selectedBackgroundColor: .cyan,
                        selectedErrorBorderColor: .red,
                        errorBorderColor: .systemRed,
                        errorBackgroundColor: .brown,
                        deselectedBorderColor: .green,
                        deselectedBackgroundColor: .orange,
                        disabledTextColor: .purple,
                        disabledBackgroundColor: .systemPurple),
                    font: .systemFont(ofSize: 24),
                    border: .init(
                        idleBorderWidth: 2,
                        selectedBorderWidth: 3),
                    placeholder: .init(
                        color: .systemGray,
                        font: .systemFont(ofSize: 20))
                ),
                    leadingView: leadingView,
                    trailingView: trailingView
        )
        
        let container = makeContainer()
        
        container.addSubview(sut)
        sut.anchor(
            .top(container.topAnchor, constant: 0, priority: .required),
            .leading(container.leadingAnchor, constant: 0, priority: .required),
            .trailing(container.trailingAnchor, constant: 0, priority: .required),
        )
        
        container.layoutIfNeeded()
        
        checkForMemoryLeaks(sut, file: file, line: line)
        return (sut, container)
    }
    
    func makeIcon(systemName: String, tintColor: UIColor = .systemGray) -> ViewUIKit {
        let container = ViewUIKit()
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: systemName)
        imageView.tintColor = tintColor
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 24),
            imageView.heightAnchor.constraint(equalToConstant: 24),
            imageView.topAnchor.constraint(equalTo: container.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            imageView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        
        return container
    }
    
    func makeLeadingLabel(text: String) -> ViewUIKit {
        let container = ViewUIKit()
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        
        return container
    }
    
    func makeContainer() -> UIView {
        let container = UIView()
        container.frame = CGRect(x: 0, y: 0, width: 390, height: 300)
        container.backgroundColor = .clear
        return container
    }
}

extension UITextField {

    /// Simulates keyboard typing:
    /// - calls delegate `shouldChangeCharactersIn`
    /// - updates `text`
    /// - moves caret
    /// - fires `.editingChanged`
    func simulateUserTyping(_ string: String) {
        if !isFirstResponder { _ = becomeFirstResponder() }
        ensureCaretExists()

        for ch in string {
            simulateUserReplace(selectedNSRangeOrCaret(), with: String(ch))
        }
    }

    /// Simulates replacement at a given NSRange (like user paste/replace/selection typing).
    func simulateUserReplace(_ range: NSRange, with replacement: String) {
        let current = text ?? ""

        // 1) Delegate gate
        if let delegate = delegate,
           delegate.responds(to: #selector(UITextFieldDelegate.textField(_:shouldChangeCharactersIn:replacementString:))) {
            let allowed = delegate.textField?(self, shouldChangeCharactersIn: range, replacementString: replacement) ?? true
            guard allowed else { return }
        }

        // 2) Apply change
        if let r = Range(range, in: current) {
            text = current.replacingCharacters(in: r, with: replacement)
        } else {
            text = current + replacement
        }

        // 3) Move caret after inserted text
        let newCaretOffset = range.location + replacement.count
        if let newPos = position(from: beginningOfDocument, offset: newCaretOffset) {
            selectedTextRange = textRange(from: newPos, to: newPos)
        }

        // 4) Fire event most formatters/masks listen to
        sendActions(for: .editingChanged)
    }

    /// Simulates backspace (deletes selection if present, otherwise deletes 1 char before caret).
    func simulateBackspace(count: Int = 1) {
        if !isFirstResponder { _ = becomeFirstResponder() }
        ensureCaretExists()

        for _ in 0..<count {
            let sel = selectedNSRangeOrCaret()
            if sel.length > 0 {
                simulateUserReplace(sel, with: "")
            } else if sel.location > 0 {
                simulateUserReplace(NSRange(location: sel.location - 1, length: 1), with: "")
            } else {
                return
            }
        }
    }

    // MARK: - Helpers

    private func ensureCaretExists() {
        if selectedTextRange == nil {
            let end = endOfDocument
            selectedTextRange = textRange(from: end, to: end)
        }
    }

    private func selectedNSRangeOrCaret() -> NSRange {
        ensureCaretExists()
        guard let range = selectedTextRange else {
            return NSRange(location: (text ?? "").count, length: 0)
        }
        let loc = offset(from: beginningOfDocument, to: range.start)
        let len = offset(from: range.start, to: range.end)
        return NSRange(location: loc, length: len)
    }
}
