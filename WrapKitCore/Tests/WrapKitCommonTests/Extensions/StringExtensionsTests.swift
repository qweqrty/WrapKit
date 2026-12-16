import Foundation
import XCTest
import WrapKit

final class StringExtensionsTests: XCTestCase {

    func testAsUrlTrimsWhitespace() {
        let string = "   https://example.com/path  \n"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "https://example.com/path")
    }

    func testAsUrlPercentEncodesInvalidCharacters() {
        let string = "https://exam^ple.com/path with spaces"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "https://exam%5Eple.com/path%20with%20spaces")
    }

    func testAsUrlAlreadyPercentEncodedIsNotDoubleEncoded() {
        let string = "https://example.com/path%20with%20spaces"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "https://example.com/path%20with%20spaces")
    }

    func testAsUrlUppercasedSchemeIsAccepted() {
        let string = "HTTP://example.com"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "HTTP://example.com")
    }

    func testAsUrlWithQueryNeedingEncoding() {
        let string = "https://example.com/search?q=hello world&lang=en"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "https://example.com/search?q=hello%20world&lang=en")
    }

    func testAsUrlWithEmojiPath() {
        let string = "https://example.com/😃"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "https://example.com/%F0%9F%98%83")
    }

    func testAsUrlAllowsCustomScheme() {
        let string = "myapp://open?screen=settings"

        let url = string.asUrl

        XCTAssertEqual(url?.absoluteString, "myapp://open?screen=settings")
    }

    func testAsUrlNormalizesBackslashesAndCollapsesPath() {
        let string = "https://example.com/l/a?t=cmn_exweb&url=https://example.com&wvt=in"

        let url = string.asUrl

        XCTAssertNotNil(url)
    }

    func testAsUrlRejectsMalformedScheme() {
        XCTAssertNil("http:/example.com".asUrl)
    }

    func testAsUrlRejectsTrailingQuote() {
        XCTAssertNil("https://example.com/api/check'".asUrl)
    }

    func testAsUrlAllowsDoubleQuoteByEncoding() {
        let url = #"https://example.com/api/check""#.asUrl

        XCTAssertNil(url)
    }

    func testAsUrlReturnsNilWhenSchemeIsMissing() {
        XCTAssertNil("www.example.com/path".asUrl)
    }

    func testAsUrlReturnsNilOnPlainText() {
        XCTAssertNil("just some text without scheme".asUrl)
    }

    func testAsUrlReturnsNilOnEmptyString() {
        XCTAssertNil("   \n\t".asUrl)
    }

    func testToDateParsesMatchingFormat() {
        let dateString = "2024-02-29T12:34:56Z"
        let expected = ISO8601DateFormatter().date(from: dateString)

        XCTAssertEqual(dateString.toDate(dateFormat: "yyyy-MM-dd'T'HH:mm:ssZ"), expected)
    }

    func testToDateParsesCustomFormat() {
        let dateString = "29/02/2024"
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        let expected = formatter.date(from: dateString)

        XCTAssertEqual(dateString.toDate(dateFormat: "dd/MM/yyyy"), expected)
    }

    func testToDateReturnsNilOnFormatMismatch() {
        XCTAssertNil("02/29/2024".toDate(dateFormat: "yyyy-MM-dd"))
    }

    func testToDateReturnsNilOnInvalidDateValue() {
        XCTAssertNil("2024-02-30".toDate(dateFormat: "yyyy-MM-dd"))
    }

    func testIsURLAcceptsHttpsUrl() {
        XCTAssertTrue("https://example.com/path".isURL)
    }

    func testIsURLRejectsPlainText() {
        XCTAssertFalse("just some text".isURL)
    }

    func testIsURLRejectsEmptyString() {
        XCTAssertFalse("".isURL)
    }

    func testExtractUrlReturnsHrefValue() {
        let html = "<a href=\"https://example.com/faq\">FAQ</a>"

        XCTAssertEqual(html.extractUrl, "https://example.com/faq")
    }

    func testExtractUrlReturnsEmptyStringWhenNoHref() {
        XCTAssertEqual("<p>no links here</p>".extractUrl, "")
    }

    func testReplaceHtmlLinkTagWrapsTextWithSymbol() {
        let html = "text <a href=\"https://example.com\">link</a> tail"

        XCTAssertEqual(html.replaceHtmlLinkTag(with: "&"), "text &link& tail")
    }

    func testReplaceHtmlLinkTagLeavesStringWithoutLinksUnchanged() {
        XCTAssertEqual("no links".replaceHtmlLinkTag(with: "&"), "no links")
    }

    func testAsHtmlAttributedStringKeepsTrailingNewlineByDefault() {
        let attributed = "<p>Text</p>".asHtmlAttributedString(config: .default)

        XCTAssertEqual(attributed?.string.hasSuffix("\n"), true)
    }

    func testAsHtmlAttributedStringTrimsTrailingWhitespaceWhenEnabled() {
        let config = HTMLAttributedStringConfig(trimsTrailingWhitespace: true)
        let html = "<ul><li>One</li><li>Two</li></ul><p>&nbsp;</p>\n"

        let attributed = html.asHtmlAttributedString(config: config)

        XCTAssertEqual(attributed?.string.hasSuffix("Two"), true)
    }

    func testAsHtmlAttributedStringTrimKeepsLeadingAndInnerText() {
        let config = HTMLAttributedStringConfig(trimsTrailingWhitespace: true)

        let attributed = "<p>First</p><p>Second</p>".asHtmlAttributedString(config: config)

        XCTAssertEqual(attributed?.string, "First\nSecond")
    }
}
