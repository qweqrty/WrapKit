import UIKit
@testable import WrapKit
import XCTest

final class DiffableTableViewDataSourceTests: XCTestCase {
    func test_onTapCell_withoutTapThrottle_firesEveryTap() {
        let tableView = UITableView()
        let sut = makeSUT(tableView: tableView)
        var callCount = 0
        sut.display(sections: makeTappableSections { callCount += 1 })

        sut.tableView(tableView, didSelectRowAt: IndexPath(row: 0, section: 0))
        sut.tableView(tableView, didSelectRowAt: IndexPath(row: 0, section: 0))

        XCTAssertEqual(callCount, 2)
    }

    func test_onTapCell_withTapThrottle_ignoresRepeatedTaps() {
        let tableView = UITableView()
        let sut = makeSUT(tableView: tableView)
        var callCount = 0
        sut.display(sections: makeTappableSections { callCount += 1 })
        tapThrottle = 10_000
        addTeardownBlock { tapThrottle = 0 }

        sut.tableView(tableView, didSelectRowAt: IndexPath(row: 0, section: 0))
        sut.tableView(tableView, didSelectRowAt: IndexPath(row: 0, section: 0))

        XCTAssertEqual(callCount, 1)
    }

    func test_swipeActionOnPress_withoutTapThrottle_firesEveryTap() {
        let tableView = UITableView()
        let sut = makeSUT(tableView: tableView)
        var callCount = 0
        sut.display(sections: makeSections(["value"]))
        sut.display(trailingSwipeActionsForIndexPath: { _ in [.init(title: "Delete", onPress: { _ in callCount += 1 })] })

        performFirstTrailingSwipeAction(sut, tableView: tableView)
        performFirstTrailingSwipeAction(sut, tableView: tableView)

        XCTAssertEqual(callCount, 2)
    }

    func test_swipeActionOnPress_withTapThrottle_ignoresRepeatedTaps() {
        let tableView = UITableView()
        let sut = makeSUT(tableView: tableView)
        var callCount = 0
        sut.display(sections: makeSections(["value"]))
        sut.display(trailingSwipeActionsForIndexPath: { _ in [.init(title: "Delete", onPress: { _ in callCount += 1 })] })
        tapThrottle = 10_000
        addTeardownBlock { tapThrottle = 0 }

        performFirstTrailingSwipeAction(sut, tableView: tableView)
        performFirstTrailingSwipeAction(sut, tableView: tableView)

        XCTAssertEqual(callCount, 1)
    }

    private func makeTappableSections(onTap: @escaping () -> Void) -> [TableSection<Void, String, Void>] {
        [.init(cells: [.init(accessibilityIdentifier: "cell-0", cell: "value", onTap: { _, _ in onTap() })])]
    }

    private func performFirstTrailingSwipeAction(
        _ sut: DiffableTableViewDataSource<Void, String, Void>,
        tableView: UITableView
    ) {
        let action = sut.tableView(tableView, trailingSwipeActionsConfigurationForRowAt: IndexPath(row: 0, section: 0))?.actions.first
        XCTAssertNotNil(action)
        guard let action else { return }
        action.handler(action, UIView()) { _ in }
    }

    func test_display_coalescesSynchronousUpdatesAndReloadsLatestSections() {
        let tableView = ReloadTrackingTableView()
        let sut = makeSUT(tableView: tableView)
        let initialReloadCount = tableView.reloadCount
        let reloadExpectation = expectation(description: "Reload latest sections")
        tableView.onReload = reloadExpectation.fulfill

        sut.display(sections: makeSections(["first"]))
        sut.display(sections: makeSections(["latest", "value"]))

        XCTAssertEqual(tableView.reloadCount, initialReloadCount)
        wait(for: [reloadExpectation], timeout: 1)
        XCTAssertEqual(tableView.reloadCount, initialReloadCount + 1)
        XCTAssertEqual(sut.tableView(tableView, numberOfRowsInSection: 0), 2)
    }

    func test_display_fromBackgroundQueue_updatesAndReloadsOnMainThread() {
        let tableView = ReloadTrackingTableView()
        let sut = makeSUT(tableView: tableView)
        let sections = makeSections(["value"])
        let reloadExpectation = expectation(description: "Reload on main thread")
        tableView.onReload = {
            XCTAssertTrue(Thread.isMainThread)
            reloadExpectation.fulfill()
        }

        DispatchQueue.global().async {
            sut.display(sections: sections)
        }

        wait(for: [reloadExpectation], timeout: 1)
        XCTAssertEqual(sut.tableView(tableView, numberOfRowsInSection: 0), 1)
    }

    func test_olderBackgroundUpdate_doesNotOverwriteNewerMainThreadUpdate() {
        XCTAssertTrue(Thread.isMainThread)
        let tableView = ReloadTrackingTableView()
        let sut = makeSUT(tableView: tableView)
        let backgroundCallReturned = DispatchSemaphore(value: 0)
        let reloadExpectation = expectation(description: "Reload latest sections")
        let olderSections = makeSections(["older"])
        tableView.onReload = reloadExpectation.fulfill

        DispatchQueue.global().async {
            sut.display(sections: olderSections)
            backgroundCallReturned.signal()
        }

        XCTAssertEqual(backgroundCallReturned.wait(timeout: .now() + 1), .success)
        sut.display(sections: makeSections(["newer", "value"]))

        wait(for: [reloadExpectation], timeout: 1)
        XCTAssertEqual(sut.tableView(tableView, numberOfRowsInSection: 0), 2)
    }

    func test_display_afterPreviousReload_schedulesAnotherReload() {
        let tableView = ReloadTrackingTableView()
        let sut = makeSUT(tableView: tableView)
        let initialReloadCount = tableView.reloadCount
        let firstReloadExpectation = expectation(description: "First reload")
        tableView.onReload = firstReloadExpectation.fulfill

        sut.display(sections: makeSections(["first"]))
        wait(for: [firstReloadExpectation], timeout: 1)

        let secondReloadExpectation = expectation(description: "Second reload")
        tableView.onReload = secondReloadExpectation.fulfill
        sut.display(sections: makeSections(["second"]))
        wait(for: [secondReloadExpectation], timeout: 1)

        XCTAssertEqual(tableView.reloadCount, initialReloadCount + 2)
    }

    private func makeSUT(
        tableView: UITableView
    ) -> DiffableTableViewDataSource<Void, String, Void> {
        DiffableTableViewDataSource(tableView: tableView) { _, _, value in
            let cell = UITableViewCell()
            cell.textLabel?.text = value
            return cell
        }
    }

    private func makeSections(_ values: [String]) -> [TableSection<Void, String, Void>] {
        [.init(cells: values.enumerated().map {
            .init(accessibilityIdentifier: "cell-\($0.offset)", cell: $0.element)
        })]
    }
}

private final class ReloadTrackingTableView: UITableView {
    private(set) var reloadCount = 0
    var onReload: (() -> Void)?

    override func reloadData() {
        reloadCount += 1
        super.reloadData()
        onReload?()
    }
}
