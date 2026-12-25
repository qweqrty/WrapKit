//
//  PaginationPresenter.swift
//  WrapKit
//
//  Created by Stas Lee on 1/8/23.
//

import Foundation
import Combine

public protocol PaginationViewOutput<PresentableItem>: AnyObject {
    associatedtype PresentableItem
    func display(model: [PresentableItem], hasMore: Bool)
    func display(isLoadingFirstPage: Bool)
    func display(isLoadingSubsequentPage: Bool)
    func display(errorAtFirstPage: ServiceError)
    func display(errorAtSubsequentPage: ServiceError)
}

public protocol PaginationViewInput<RemoteItem>: AnyObject {
    associatedtype RemoteItem
    
    var remoteItemsStorage: any Storage<[RemoteItem]> { get }
    
    func refresh()
    func loadNextPage()
}

public struct PaginationRequest {
    public init(page: Int, date: Date, perPage: Int) {
        self.page = page
        self.date = date
        self.perPage = perPage
    }
    
    public let page: Int
    public let date: Date
    public let perPage: Int
}

open class PaginationPresenter<ServicePaginationRequest, ServicePaginationResponse, RemoteItem, PresentableModel> {
    public let remoteItemsStorage: any Storage<[RemoteItem]>
    
    private(set) var date: Date
    private(set) var page: Int
    private(set) var totalPages: Int?
    
    public var mapRequest: ((PaginationRequest) -> ServicePaginationRequest?)
    private let perPage: Int
    private let service: any Service<ServicePaginationRequest, ServicePaginationResponse> // Expected to be SerialServiceDecorator
    private let mapToTotalPages: ((ServicePaginationResponse) -> Int)
    private let mapFromResponseToRemoteItems: ((ServicePaginationResponse) -> [RemoteItem])
    private let mapFromRemoteItemToPresentable: ((RemoteItem) -> PresentableModel)
    private var ongoingRequestID: UUID?
    private var cancellables = Set<AnyCancellable>()
    
    let initialPage: Int
    
    public weak var view: (any PaginationViewOutput<PresentableModel>)?
    
    public init(
        service: any Service<ServicePaginationRequest, ServicePaginationResponse>,
        mapRequest: @escaping ((PaginationRequest) -> ServicePaginationRequest?),
        mapToTotalPages: @escaping ((ServicePaginationResponse) -> Int),
        mapFromResponseToRemoteItems: @escaping ((ServicePaginationResponse) -> [RemoteItem]),
        mapFromRemoteItemToPresentable: @escaping ((RemoteItem) -> PresentableModel),
        remoteItemsStorage: any Storage<[RemoteItem]>,
        timestamp: Date = Date(),
        initialPage: Int = 1,
        perPage: Int = 10
    ) {
        self.service = service
        self.date = timestamp
        self.initialPage = initialPage
        self.page = initialPage
        self.remoteItemsStorage = remoteItemsStorage
        self.perPage = perPage
        self.mapRequest = mapRequest
        self.mapToTotalPages = mapToTotalPages
        self.mapFromResponseToRemoteItems  = mapFromResponseToRemoteItems
        self.mapFromRemoteItemToPresentable = mapFromRemoteItemToPresentable
    }
}

extension PaginationPresenter: PaginationViewInput {
    /// Reloads all the pages that are already loaded. A running request is cancelled: its items may be outdated.
    public func refresh() {
        let pagesToReload = pagesCount(forItems: remoteItemsStorage.get()?.count ?? 0)
        guard let request = mapRequest(.init(page: initialPage, date: Date(), perPage: pagesToReload * perPage)) else { return }
        date = Date()
        page = initialPage
        cancellables.removeAll()
        
        view?.display(isLoadingSubsequentPage: false)
        view?.display(isLoadingFirstPage: true)
        load(
            request,
            onSuccess: { [weak self] response in
                self?.handleRefresh(response: response, requestedPages: pagesToReload)
            },
            onError: { [weak self] error in
                guard let self = self else { return }
                self.handle(error: error, at: self.initialPage)
            },
            onCompletion: { [weak self] in
                self?.view?.display(isLoadingFirstPage: false)
            }
        )
    }
    
    /// Does nothing while another request is running: lists ask for the next page on every scroll event.
    public func loadNextPage() {
        guard ongoingRequestID == nil, hasMore else { return }
        let nextPage = page + 1
        guard let request = mapRequest(.init(page: nextPage, date: date, perPage: perPage)) else { return }
        view?.display(isLoadingSubsequentPage: true)
        load(
            request,
            onSuccess: { [weak self] response in
                self?.handleNextPage(response: response, page: nextPage)
            },
            onError: { [weak self] error in
                self?.handle(error: error, at: nextPage)
            },
            onCompletion: { [weak self] in
                guard let self = self, self.ongoingRequestID == nil else { return }
                self.view?.display(isLoadingSubsequentPage: false)
            }
        )
    }
}

private extension PaginationPresenter {
    var hasMore: Bool {
        initialPage + (totalPages ?? 0) - 1 >= page
    }

    func pagesCount(forItems count: Int) -> Int {
        guard count > 0, perPage > 0 else { return 1 }
        return (count - 1) / perPage + 1
    }

    func load(
        _ request: ServicePaginationRequest,
        onSuccess: @escaping (ServicePaginationResponse) -> Void,
        onError: @escaping (ServiceError) -> Void,
        onCompletion: @escaping () -> Void
    ) {
        let id = UUID()
        ongoingRequestID = id
        service.make(request: request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.finishRequest(id)
                    if case .failure(let error) = completion {
                        onError(error)
                    }
                    onCompletion()
                },
                receiveValue: { [weak self] response in
                    self?.finishRequest(id)
                    onSuccess(response)
                }
            )
            .store(in: &cancellables)
    }
    
    /// Called before the view is notified, so that it can ask for the next page right from `display(model:hasMore:)`.
    func finishRequest(_ id: UUID) {
        guard ongoingRequestID == id else { return }
        ongoingRequestID = nil
    }

    func handleRefresh(response: ServicePaginationResponse, requestedPages: Int) {
        let remoteItems = mapFromResponseToRemoteItems(response)
        // The service may limit `perPage` and return less than requested.
        page = initialPage + min(requestedPages, pagesCount(forItems: remoteItems.count)) - 1
        // The response counts pages of the requested size. The next page response brings the exact number.
        let responsePages = mapToTotalPages(response)
        let (scaledPages, isOverflow) = responsePages.multipliedReportingOverflow(by: requestedPages)
        totalPages = isOverflow ? responsePages : scaledPages
        show(remoteItems: remoteItems)
    }

    func handleNextPage(response: ServicePaginationResponse, page: Int) {
        let previousItems = page == initialPage ? [] : remoteItemsStorage.get() ?? []
        self.page = page
        totalPages = mapToTotalPages(response)
        show(remoteItems: previousItems + mapFromResponseToRemoteItems(response))
    }

    func handle(error: ServiceError, at failedPage: Int) {
        page = failedPage - 1
        if failedPage == initialPage {
            view?.display(errorAtFirstPage: error)
        } else {
            view?.display(errorAtSubsequentPage: error)
        }
    }

    func show(remoteItems: [RemoteItem]) {
        remoteItemsStorage.set(model: remoteItems)
        view?.display(model: remoteItems.map { mapFromRemoteItemToPresentable($0) }, hasMore: hasMore)
    }
}
