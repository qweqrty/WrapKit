import UIKit
@testable import WrapKit
import XCTest

final class ChunkedTextFieldBorderTests: XCTestCase {
    func test_invalidState_afterThemeChange_updatesBorderColorOfEveryCell() {
        let (sut, window) = makeSUT(theme: .dark)
        sut.display(isValid: false)
        XCTAssertEqual(borderColors(of: sut), Array(repeating: Self.errorDark, count: Self.count))

        apply(theme: .light, to: window)
        XCTAssertEqual(borderColors(of: sut), Array(repeating: Self.errorLight, count: Self.count))

        apply(theme: .dark, to: window)
        XCTAssertEqual(borderColors(of: sut), Array(repeating: Self.errorDark, count: Self.count))
    }

    func test_invalidState_resolvesBorderColorWithOwnThemeInsteadOfCurrentOne() {
        let (sut, _) = makeSUT(theme: .light)

        UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
            sut.display(isValid: false)
        }

        XCTAssertEqual(borderColors(of: sut), Array(repeating: Self.errorLight, count: Self.count))
    }

    func test_validState_afterThemeChange_keepsIdleBorder() {
        let (sut, window) = makeSUT(theme: .dark)

        apply(theme: .light, to: window)

        XCTAssertEqual(borderColors(of: sut), Array(repeating: Self.idleLight, count: Self.count))
        XCTAssertEqual(cells(of: sut).map(\.layer.borderWidth), Array(repeating: 0, count: Self.count))
    }
}

private extension ChunkedTextFieldBorderTests {
    static let count = 4
    static let errorLight = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    static let errorDark = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    static let idleLight = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    static let idleDark = UIColor(red: 1, green: 1, blue: 0, alpha: 1)

    func makeSUT(theme: UIUserInterfaceStyle) -> (sut: ChunkedTextField, window: UIWindow) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 200))
        let sut = ChunkedTextField(count: Self.count, appearance: makeAppearance())
        sut.frame = CGRect(x: 0, y: 0, width: 320, height: 48)
        window.addSubview(sut)
        window.isHidden = false
        addTeardownBlock { window.isHidden = true }
        apply(theme: theme, to: window)
        return (sut, window)
    }

    func apply(theme: UIUserInterfaceStyle, to window: UIWindow) {
        window.overrideUserInterfaceStyle = theme
        window.layoutIfNeeded()
        // Trait changes reach the subviews on the next run loop pass.
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }

    func cells(of sut: ChunkedTextField) -> [UIView] {
        sut.stackView.arrangedSubviews
    }

    func borderColors(of sut: ChunkedTextField) -> [UIColor?] {
        cells(of: sut).map { $0.layer.borderColor.map(UIColor.init(cgColor:)) }
    }

    func makeAppearance() -> TextfieldAppearance {
        let error = dynamicColor(light: Self.errorLight, dark: Self.errorDark)
        let idle = dynamicColor(light: Self.idleLight, dark: Self.idleDark)
        return TextfieldAppearance(
            colors: .init(
                textColor: .black,
                selectedBorderColor: .black,
                selectedBackgroundColor: .white,
                selectedErrorBorderColor: .black,
                errorBorderColor: error,
                errorBackgroundColor: error,
                deselectedBorderColor: idle,
                deselectedBackgroundColor: idle,
                disabledTextColor: .black,
                disabledBackgroundColor: .white
            ),
            font: .systemFont(ofSize: 16),
            border: .init(idleBorderWidth: 0, selectedBorderWidth: 1),
            placeholder: nil
        )
    }

    func dynamicColor(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }
}
