import UIKit
@testable import WrapKit
import XCTest

final class DiffableCollectionViewDataSourceTests: XCTestCase {
    func test_onTapCell_withoutTapThrottle_firesEveryTap() {
        let (sut, collectionView) = makeSUT()
        var callCount = 0
        sut.display(sections: makeTappableSections { callCount += 1 })

        sut.collectionView(collectionView, didSelectItemAt: IndexPath(item: 0, section: 0))
        sut.collectionView(collectionView, didSelectItemAt: IndexPath(item: 0, section: 0))

        XCTAssertEqual(callCount, 2)
    }

    func test_onTapCell_withTapThrottle_ignoresRepeatedTaps() {
        let (sut, collectionView) = makeSUT()
        var callCount = 0
        sut.display(sections: makeTappableSections { callCount += 1 })
        tapThrottle = 10_000
        addTeardownBlock { tapThrottle = 0 }

        sut.collectionView(collectionView, didSelectItemAt: IndexPath(item: 0, section: 0))
        sut.collectionView(collectionView, didSelectItemAt: IndexPath(item: 0, section: 0))

        XCTAssertEqual(callCount, 1)
    }

    private func makeSUT() -> (DiffableCollectionViewDataSource<Void, String, Void>, UICollectionView) {
        let collectionView = UICollectionView(
            frame: CGRect(x: 0, y: 0, width: 320, height: 200),
            collectionViewLayout: UICollectionViewFlowLayout()
        )
        let sut = DiffableCollectionViewDataSource<Void, String, Void>(collectionView: collectionView) { _, _, _ in
            UICollectionViewCell()
        }
        return (sut, collectionView)
    }

    private func makeTappableSections(onTap: @escaping () -> Void) -> [TableSection<Void, String, Void>] {
        [.init(cells: [.init(accessibilityIdentifier: "cell-0", cell: "value", onTap: { _, _ in onTap() })])]
    }
}
