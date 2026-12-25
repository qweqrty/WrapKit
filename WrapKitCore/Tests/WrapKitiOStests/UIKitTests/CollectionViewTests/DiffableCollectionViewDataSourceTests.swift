import UIKit
@testable import WrapKit
import XCTest

final class DiffableCollectionViewDataSourceTests: XCTestCase {
    private let pageFrame = CGRect(x: 0, y: 0, width: 300, height: 100)
    private let scrollInterval: TimeInterval = 0.1
    private var window: UIWindow?

    override func tearDown() {
        window?.isHidden = true
        window = nil
        super.tearDown()
    }

    func test_autoscroll_startsWhenCollectionViewEntersWindow() {
        let collectionView = AutoscrollTrackingCollectionView()
        let sut = makeSUT(collectionView: collectionView)

        sut.display(sections: makeSections())
        expectAutoscroll(of: collectionView, isExpected: false)

        show(collectionView)
        expectAutoscroll(of: collectionView, isExpected: true)
    }

    func test_autoscroll_stopsWhileCollectionViewIsOutOfWindow() {
        let collectionView = AutoscrollTrackingCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        show(collectionView)
        sut.display(sections: makeSections())
        expectAutoscroll(of: collectionView, isExpected: true)

        collectionView.removeFromSuperview()
        expectAutoscroll(of: collectionView, isExpected: false)

        sut.display(sections: makeSections())
        expectAutoscroll(of: collectionView, isExpected: false)

        show(collectionView)
        expectAutoscroll(of: collectionView, isExpected: true)
    }

    func test_autoscroll_continuesAfterLeavingWindowDuringScroll() {
        let collectionView = AutoscrollTrackingCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        show(collectionView)
        sut.display(sections: makeSections())

        expectAutoscroll(of: collectionView, isExpected: true) { collectionView.removeFromSuperview() }

        show(collectionView)
        expectAutoscroll(of: collectionView, isExpected: true)
    }

    func test_autoscroll_stopsInBackground() {
        let collectionView = AutoscrollTrackingCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        show(collectionView)
        sut.display(sections: makeSections())
        expectAutoscroll(of: collectionView, isExpected: true)

        NotificationCenter.default.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        expectAutoscroll(of: collectionView, isExpected: false)

        NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        expectAutoscroll(of: collectionView, isExpected: true)
    }

    func test_autoscroll_foregroundDoesNotStartOutOfWindow() {
        let collectionView = AutoscrollTrackingCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        sut.display(sections: makeSections())

        NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        expectAutoscroll(of: collectionView, isExpected: false)
    }

    func test_autoscroll_ofPlainUICollectionView_doesNotDependOnWindow() {
        let collectionView = UICollectionView(frame: pageFrame, collectionViewLayout: UICollectionViewFlowLayout())
        let sut = makeSUT(collectionView: collectionView)
        let scrolled = expectation(description: "Autoscroll")
        scrolled.assertForOverFulfill = false
        sut.didScrollViewDidScroll = { scrollView in
            if scrollView.contentOffset.x > 0 { scrolled.fulfill() }
        }

        sut.display(sections: makeSections())

        wait(for: [scrolled], timeout: 2)
    }

    private func makeSUT(
        collectionView: UICollectionView
    ) -> DiffableCollectionViewDataSource<Void, String, Void> {
        collectionView.frame = pageFrame
        collectionView.isPagingEnabled = true
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout
        layout?.scrollDirection = .horizontal
        layout?.minimumLineSpacing = 0
        let sut = DiffableCollectionViewDataSource<Void, String, Void>(
            collectionView: collectionView
        ) { collectionView, indexPath, _ in
            collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
        }
        sut.sizeForItemAt = { [pageFrame] _ in pageFrame.size }
        return sut
    }

    private func makeSections() -> [TableSection<Void, String, Void>] {
        [
            .init(
                cells: ["first", "second", "third"].map { .init(cell: $0) },
                carouselConfig: .init(
                    isAutoscrollEnabled: true,
                    isEndlessScrollEnabled: true,
                    scrollInterval: scrollInterval
                )
            )
        ]
    }

    private func show(_ collectionView: UICollectionView) {
        let window = self.window ?? UIWindow(frame: pageFrame)
        window.isHidden = false
        window.addSubview(collectionView)
        self.window = window
    }

    private func expectAutoscroll(
        of collectionView: AutoscrollTrackingCollectionView,
        isExpected: Bool,
        onAutoscroll: (() -> Void)? = nil
    ) {
        let autoscroll = expectation(description: "Autoscroll")
        autoscroll.isInverted = !isExpected
        autoscroll.assertForOverFulfill = false
        collectionView.onAutoscroll = {
            onAutoscroll?()
            autoscroll.fulfill()
        }
        wait(for: [autoscroll], timeout: isExpected ? 2 : scrollInterval * 5)
        collectionView.onAutoscroll = nil
    }
}

private final class AutoscrollTrackingCollectionView: CollectionView {
    var onAutoscroll: (() -> Void)?

    init() {
        super.init(cells: [])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func scrollToItem(
        at indexPath: IndexPath,
        at scrollPosition: UICollectionView.ScrollPosition,
        animated: Bool
    ) {
        super.scrollToItem(at: indexPath, at: scrollPosition, animated: animated)
        if animated { onAutoscroll?() }
    }
}
