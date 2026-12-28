import UIKit
@testable import WrapKit
import XCTest

final class DiffableCollectionViewDataSourceTests: XCTestCase {
    func test_scrollViewDidScroll_beforeSectionsAreDisplayed_onlyForwardsScroll() {
        let collectionView = makeCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        var scrollCallCount = 0
        sut.didScrollViewDidScroll = { _ in scrollCallCount += 1 }

        sut.scrollViewDidScroll(collectionView)

        XCTAssertEqual(collectionView.numberOfSections, 0)
        XCTAssertEqual(scrollCallCount, 1)
        XCTAssertEqual(collectionView.contentOffset, .zero)
    }

    func test_scrollViewDidScroll_afterSectionsAreCleared_onlyForwardsScroll() {
        let collectionView = makeCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        sut.display(sections: [.init(cells: [.init(cell: "first")])])
        collectionView.layoutIfNeeded()
        sut.display(sections: [])
        collectionView.layoutIfNeeded()
        var scrollCallCount = 0
        sut.didScrollViewDidScroll = { _ in scrollCallCount += 1 }

        sut.scrollViewDidScroll(collectionView)

        XCTAssertEqual(collectionView.numberOfSections, 0)
        XCTAssertEqual(scrollCallCount, 1)
    }

    func test_scrollViewDidScroll_endlessCarouselBeforeStart_jumpsToDuplicatedPage() {
        let collectionView = makeCollectionView()
        let sut = makeSUT(collectionView: collectionView)
        sut.display(sections: [
            .init(
                cells: [.init(cell: "first"), .init(cell: "second")],
                carouselConfig: .init(isAutoscrollEnabled: false, isEndlessScrollEnabled: true)
            )
        ])
        collectionView.layoutIfNeeded()

        collectionView.contentOffset.x = -10

        XCTAssertEqual(collectionView.contentOffset.x, Self.pageSize.width * 2)
    }
}

private extension DiffableCollectionViewDataSourceTests {
    static let pageSize = CGSize(width: 100, height: 100)

    func makeCollectionView() -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = Self.pageSize
        layout.minimumInteritemSpacing = 0
        let collectionView = UICollectionView(
            frame: CGRect(origin: .zero, size: Self.pageSize),
            collectionViewLayout: layout
        )
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "cell")
        return collectionView
    }

    func makeSUT(collectionView: UICollectionView) -> DiffableCollectionViewDataSource<Void, String, Void> {
        DiffableCollectionViewDataSource(collectionView: collectionView) { collectionView, indexPath, _ in
            collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath)
        }
    }
}
