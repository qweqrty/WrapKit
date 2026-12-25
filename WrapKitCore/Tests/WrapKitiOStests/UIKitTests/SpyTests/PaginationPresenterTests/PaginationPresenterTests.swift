#if os(iOS) || targetEnvironment(macCatalyst)
//
//  PaginationPresenterTests.swift
//  WrapKit
//
//  Created by Urmatbek Marat Uulu on 25/12/25.
//

//
//  PaginationPresenterTests.swift
//  WrapKit
//
//  Created by Urmatbek Marat Uulu on 25/12/25.
//

import WrapKit
import XCTest
import WrapKitTestUtils
import Combine

final class PaginationPresenterTests: XCTestCase {
    
    // MARK:  - refresh() tests
    func test_refresh_sendsCorrectRequestToService() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let serviceSpy = components.serviceSpy
        
        // WHEN
        sut.refresh()
        
        // THEN
        XCTAssertEqual(serviceSpy.requests[0].page, 1)
        XCTAssertEqual(serviceSpy.requests[0].perPage, 10)
    }
    
    func test_refresh_refresh_paginationOutput_display_subSequentPage() {
        // GIVEN
        let components = makeSUT()
        let viewSpy = components.viewSpy
        let sut = components.sut
        
        // WHEN
        sut.refresh()
        
        // THEN
        XCTAssertEqual(viewSpy.messages[0], .displayIsLoadingSubsequentPage(isLoadingSubsequentPage: false))
    }
    
    func test_refresh_display_isLoadingFirstPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        
        // WHEN
        sut.refresh()
        
        // THEN
        XCTAssertEqual(viewSpy.messages[1], .displayIsLoadingFirstPage(isLoadingFirstPage: true))
    }
    
    func test_refresh_onSuccess_handlesResponseAndDisplaysModel() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let testItems = [TestItem(id: "1", value: "Test")]
        let response = TestResponse(items: testItems, totalPages: 1)
        
        let expectation = expectation(description: "Completion called")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(response), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertEqual(viewSpy.capturedDisplayModel.count, 1)
            XCTAssertEqual(viewSpy.capturedDisplayModel[0].model.count, 1)
            XCTAssertEqual(viewSpy.capturedDisplayModel[0].model[0].id, "1")
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func test_refresh_onError_handlesErrorAndDisplaysError() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let error = ServiceError.message("test")
        
        let expectation = expectation(description: "Error handled")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .failure(error), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertEqual(viewSpy.capturedDisplayErrorAtFirstPage.count, 1)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func test_refresh_onCompletion_stopsLoadingFirstPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let response = TestResponse(items: [], totalPages: 1)
        
        let expectation = expectation(description: "Completion called")
        
        // WHEN
        sut.refresh()
        XCTAssertEqual(viewSpy.capturedDisplayIsLoadingFirstPage[0], true)
        serviceSpy.complete(with: .success(response), at: 0)
        
        // TODO: - Stas
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertEqual(viewSpy.capturedDisplayIsLoadingFirstPage[1], false)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - loadNextPage() tests
    
    func test_loadNextPage_sendsCorrectRequestToService() {
        // GIVNE
        let components = makeSUT()
        let sut = components.sut
        let serviceSpy = components.serviceSpy
        let response = TestResponse(items: [], totalPages: 2)
        
        let expectation = expectation(description: "First page loaded")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(response), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            sut.loadNextPage()
            
            XCTAssertEqual(serviceSpy.requests.count, 2)
            XCTAssertEqual(serviceSpy.requests[1].page, 2)
            XCTAssertEqual(serviceSpy.requests[1].perPage, 10)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func test_loadNextPage_display_isLoadingSubsequentPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let response = TestResponse(items: [], totalPages: 2)
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(response), at: 0)
        
        let exp = expectation(description: "Wait for loadPage")
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            sut.loadNextPage()
            
            XCTAssertEqual(viewSpy.messages[4], .displayIsLoadingSubsequentPage(isLoadingSubsequentPage: true))
            exp.fulfill()
        }
        
        wait(for: [exp], timeout: 1.0)
    }
    
    func test_loadNextPage_onSuccess_handlesResponseAndDisplaysModel() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let firstPageItems = [TestItem(id: "1", value: "First")]
        let secondPageItems = [TestItem(id: "2", value: "Second")]
        let firstResponse = TestResponse(items: firstPageItems, totalPages: 2)
        let secondResponse = TestResponse(items: secondPageItems, totalPages: 2)
        
        let expectation = expectation(description: "Second page loaded")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(firstResponse), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let previousCount = viewSpy.capturedDisplayModel.count
            
            sut.loadNextPage()
            serviceSpy.complete(with: .success(secondResponse), at: 1)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                // Проверяем что onSuccess добавил новые элементы
                XCTAssertEqual(viewSpy.capturedDisplayModel.count, previousCount + 1)
                let lastModel = viewSpy.capturedDisplayModel[1]
                XCTAssertEqual(lastModel.model.count, 2) // Первая + вторая страница
                XCTAssertEqual(lastModel.model[0].id, "1")
                XCTAssertEqual(lastModel.model[1].id, "2")
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func test_loadNextPage_onError_handlesErrorAndDisplaysError() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let response = TestResponse(items: [], totalPages: 2)
        let error = ServiceError.message("test")
        
        let expectation = expectation(description: "Error handled")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(response), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            sut.loadNextPage()
            serviceSpy.complete(with: .failure(error), at: 1)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                XCTAssertEqual(viewSpy.capturedDisplayErrorAtSubsequentPage.count, 1)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func test_loadNextPage_onCompletion_stopsLoadingSubsequentPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let viewSpy = components.viewSpy
        let serviceSpy = components.serviceSpy
        let firstResponse = TestResponse(items: [], totalPages: 2)
        let secondResponse = TestResponse(items: [], totalPages: 2)
        
        let expectation = expectation(description: "Completion called")
        
        // WHEN
        sut.refresh()
        serviceSpy.complete(with: .success(firstResponse), at: 0)
        
        // THEN
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            sut.loadNextPage()
            serviceSpy.complete(with: .success(secondResponse), at: 1)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                XCTAssertEqual(viewSpy.capturedDisplayIsLoadingSubsequentPage[2], false)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 2.0)
    }

    // MARK: - Overlapping requests and paging after refresh

    func test_loadNextPage_whilePreviousPageIsLoading_doesNotSkipPages() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 45)

        // WHEN
        sut.loadNextPage()
        sut.loadNextPage()
        sut.loadNextPage()
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 2])
        complete(components, at: 1, totalItems: 45)
        sut.loadNextPage()

        // THEN
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 2, 3])
    }

    func test_loadNextPage_whileRefreshIsLoading_sendsNoRequest() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 45)

        // WHEN
        sut.refresh()
        sut.loadNextPage()

        // THEN
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 1])
    }

    func test_loadNextPage_afterError_requestsSamePageAgain() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 45)

        // WHEN
        sut.loadNextPage()
        components.serviceSpy.complete(with: .failure(.connectivity), at: 1)
        waitForMainQueue()
        sut.loadNextPage()
        complete(components, at: 2, totalItems: 45)

        // THEN
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 2, 2])
        XCTAssertEqual(displayedIds(components), ids(1...20))
    }

    func test_loadNextPage_afterFirstPageError_requestsFirstPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        components.serviceSpy.complete(with: .failure(.connectivity), at: 0)
        waitForMainQueue()

        // WHEN
        sut.loadNextPage()
        complete(components, at: 1, totalItems: 45)

        // THEN
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 1])
        XCTAssertEqual(displayedIds(components), ids(1...10))
    }

    func test_loadNextPage_calledWhileViewDisplaysModel_sendsRequest() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        let view = PaginationViewStub()
        sut.refresh()
        complete(components, at: 0, totalItems: 45)
        sut.view = view
        view.onDisplayModel = { [weak sut] in sut?.loadNextPage() }

        // WHEN
        sut.loadNextPage()
        complete(components, at: 1, totalItems: 45)

        // THEN
        XCTAssertEqual(components.serviceSpy.requests.map(\.page), [1, 2, 3])
        XCTAssertEqual(view.isLoadingSubsequentPage, true)
    }

    func test_refresh_afterPartiallyFilledLastPage_continuesWithoutRepeatsAndGaps() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 25)
        sut.loadNextPage()
        complete(components, at: 1, totalItems: 25)
        sut.loadNextPage()
        complete(components, at: 2, totalItems: 25)
        XCTAssertEqual(displayedIds(components), ids(1...25))

        // WHEN
        sut.refresh()
        complete(components, at: 3, totalItems: 45)
        sut.loadNextPage()
        complete(components, at: 4, totalItems: 45)
        sut.loadNextPage()
        complete(components, at: 5, totalItems: 45)

        // THEN
        XCTAssertEqual(displayedIds(components), ids(1...45))
    }

    func test_refresh_whenServiceLimitsPerPage_continuesAfterReceivedItems() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 45)
        sut.loadNextPage()
        complete(components, at: 1, totalItems: 45)
        sut.loadNextPage()
        complete(components, at: 2, totalItems: 45)

        // WHEN
        sut.refresh()
        complete(components, at: 3, totalItems: 45, maxPerPage: 20)
        sut.loadNextPage()
        complete(components, at: 4, totalItems: 45, maxPerPage: 20)

        // THEN
        XCTAssertEqual(displayedIds(components), ids(1...30))
    }

    func test_refresh_whileNextPageIsLoading_ignoresLateNextPage() {
        // GIVEN
        let components = makeSUT()
        let sut = components.sut
        sut.refresh()
        complete(components, at: 0, totalItems: 45)
        sut.loadNextPage()

        // WHEN
        sut.refresh()
        complete(components, at: 2, totalItems: 45)
        complete(components, at: 1, totalItems: 45)

        // THEN
        XCTAssertEqual(displayedIds(components), ids(1...10))
        XCTAssertEqual(components.storage.get()?.map(\.id), ids(1...10))
        XCTAssertEqual(components.viewSpy.capturedDisplayModel.count, 2)
    }
}

fileprivate extension PaginationPresenterTests {
    typealias SUT = PaginationPresenter<TestRequest, TestResponse, TestItem, TestPresentableItem>
    
    struct TestRequest: Equatable {
        let page: Int
        let date: Date
        let perPage: Int
    }
    
    struct TestResponse: Equatable {
        let items: [TestItem]
        let totalPages: Int
    }
    
    struct TestItem: Equatable, Hashable {
        let id: String
        let value: String
    }
    
    struct TestPresentableItem: Equatable {
        let id: String
        let displayValue: String
    }
    
    struct SUTComponents {
        let sut: SUT
        let viewSpy: PaginationViewOutputSpy<TestPresentableItem>
        let serviceSpy: ServiceSpy<TestRequest, TestResponse>
        let storage: any Storage<[TestItem]>
    }
    
    final class PaginationViewStub: PaginationViewOutput {
        var onDisplayModel: (() -> Void)?
        private(set) var isLoadingSubsequentPage: Bool?

        func display(model: [TestPresentableItem], hasMore: Bool) { onDisplayModel?() }
        func display(isLoadingFirstPage: Bool) {}
        func display(isLoadingSubsequentPage: Bool) { self.isLoadingSubsequentPage = isLoadingSubsequentPage }
        func display(errorAtFirstPage: ServiceError) {}
        func display(errorAtSubsequentPage: ServiceError) {}
    }

    /// Answers the request at `index` like a page-based backend that stores items "1"..."totalItems".
    func complete(
        _ components: SUTComponents,
        at index: Int,
        totalItems: Int,
        maxPerPage: Int = .max,
        file: StaticString = #file,
        line: UInt = #line
    ) {
        guard components.serviceSpy.requests.indices.contains(index) else {
            return XCTFail("No request at index \(index)", file: file, line: line)
        }
        let request = components.serviceSpy.requests[index]
        let perPage = min(request.perPage, maxPerPage)
        let items = (1...totalItems)
            .dropFirst((request.page - 1) * perPage)
            .prefix(perPage)
            .map { TestItem(id: "\($0)", value: "Item \($0)") }
        let totalPages = (totalItems + perPage - 1) / perPage
        components.serviceSpy.complete(with: .success(.init(items: items, totalPages: totalPages)), at: index)
        waitForMainQueue()
    }

    func waitForMainQueue() {
        let expectation = expectation(description: "Main queue drained")
        DispatchQueue.main.async { expectation.fulfill() }
        wait(for: [expectation], timeout: 1.0)
    }

    func displayedIds(_ components: SUTComponents) -> [String]? {
        components.viewSpy.capturedDisplayModel.last?.model.map(\.id)
    }

    func ids(_ range: ClosedRange<Int>) -> [String] {
        range.map(String.init)
    }

    func makeSUT(
        initialPage: Int = 1,
        perPage: Int = 10,
        file: StaticString = #file,
        line: UInt = #line
    ) -> SUTComponents {
        let serviceSpy = ServiceSpy<TestRequest, TestResponse>()
        let storage = InMemoryStorage<[TestItem]>()
        let viewSpy = PaginationViewOutputSpy<TestPresentableItem>()
        
        let sut = PaginationPresenter(
            service: serviceSpy,
            mapRequest: { (paginationRequest: PaginationRequest) -> TestRequest? in
                TestRequest(
                    page: paginationRequest.page,
                    date: paginationRequest.date,
                    perPage: paginationRequest.perPage
                )
            },
            mapToTotalPages: { (response: TestResponse) -> Int in
                response.totalPages
            },
            mapFromResponseToRemoteItems: { (response: TestResponse) -> [TestItem] in
                response.items
            },
            mapFromRemoteItemToPresentable: { (item: TestItem) -> TestPresentableItem in
                TestPresentableItem(id: item.id, displayValue: item.value)
            },
            remoteItemsStorage: storage,
            timestamp: Date(),
            initialPage: initialPage,
            perPage: perPage
        )
        
        sut.view = viewSpy
        
        checkForMemoryLeaks(sut, file: file, line: line)
        checkForMemoryLeaks(viewSpy, file: file, line: line)
        checkForMemoryLeaks(serviceSpy, file: file, line: line)
        
        return SUTComponents(
            sut: sut,
            viewSpy: viewSpy,
            serviceSpy: serviceSpy,
            storage: storage
        )
    }
}
#endif
