import Foundation

public class AuthenticatedHTTPClientDecorator: HTTPClient {
    public enum AuthenticationPolicyResult {
        case authenticated
        case needsRefresh(onErrorMessage: String?)
        case logout(message: String?)
    }

    public typealias EnrichRequestWithToken = (URLRequest, String) -> URLRequest
    public typealias AuthenticationPolicy = ((Data, HTTPURLResponse)) -> AuthenticationPolicyResult

    /// Share one session between clients that use the same credentials.
    public final class Session {
        public static let shared = Session()

        // Synchronous HTTPClient/Storage APIs also run on older deployment targets.
        // All session state and credential mutations are serialized by this lock.
        // Requests hold it only for in-memory state and read the token outside of it
        // (see `dispatch`). Storage I/O under the lock is limited to `readCredentials`
        // closures and credential changes (login, logout, refresh), so a thread waiting
        // here waits for one of those, not for another request's keychain read.
        private let lock = NSRecursiveLock()
        private var currentIdentifier = UUID()
        private var active = true
        private var invalidationHandlers: [UUID: () -> Void] = [:]
        private var lockDepth = 0
        private var deferredCallbacks: [() -> Void] = []
        fileprivate var refresh: Refresh?
        fileprivate var hasHandledUnauthenticated = false
        fileprivate var refreshedAccessToken: String?

        public init() {}

        public var identifier: UUID { synchronized { currentIdentifier } }
        public var isRefreshing: Bool { synchronized { refresh != nil } }
        public var isActive: Bool { synchronized { active } }

        /// Returns `read()` with the session it belongs to. `read` runs under the session lock,
        /// and other threads, the main one included, wait for it: keep it to storage reads.
        public func readCredentials<T>(_ read: () -> T) -> (sessionID: UUID, value: T, isActive: Bool) {
            synchronized { (currentIdentifier, read(), active) }
        }

        /// Use for login/logout credential writes. Work started by the previous
        /// session cannot persist tokens or continue requests in the new session.
        public func updateCredentials(_ update: () -> Void) {
            _ = changeCredentials(ifCurrent: nil, active: true, update)
        }

        @discardableResult
        public func updateCredentials(ifCurrent sessionID: UUID, _ update: () -> Void) -> Bool {
            changeCredentials(ifCurrent: sessionID, active: true, update)
        }

        public func invalidateCredentials(_ clear: () -> Void) {
            _ = changeCredentials(ifCurrent: nil, active: false, clear)
        }

        @discardableResult
        public func invalidateCredentials(ifCurrent sessionID: UUID, _ clear: () -> Void) -> Bool {
            changeCredentials(ifCurrent: sessionID, active: false, clear)
        }

        private func changeCredentials(ifCurrent sessionID: UUID?, active: Bool, _ update: () -> Void) -> Bool {
            synchronized {
                guard sessionID == nil || sessionID == currentIdentifier else { return false }
                currentIdentifier = UUID()
                self.active = active
                hasHandledUnauthenticated = !active
                refreshedAccessToken = nil
                let pending = invalidateLocked()
                deferredCallbacks.append(contentsOf: pending)
                update()
                return true
            }
        }

        @discardableResult
        public func onInvalidation(of sessionID: UUID, perform action: @escaping () -> Void) -> UUID {
            let id = UUID()
            let invalid = synchronized { () -> Bool in
                guard sessionID == currentIdentifier else { return true }
                invalidationHandlers[id] = action
                return false
            }
            if invalid { deliver([action]) }
            return id
        }

        public func removeInvalidationHandler(_ id: UUID) {
            synchronized { invalidationHandlers[id] = nil }
        }

        fileprivate func synchronized<T>(_ action: () -> T) -> T {
            lock.lock()
            lockDepth += 1
            let result = action()
            lockDepth -= 1
            let callbacks = lockDepth == 0 ? deferredCallbacks : []
            if lockDepth == 0 { deferredCallbacks.removeAll() }
            lock.unlock()
            callbacks.forEach { $0() }
            return result
        }

        // Storage publishers may reenter the session while a credential write is
        // in progress. Deliver lifecycle callbacks after the outer transaction.
        fileprivate func deliver(_ callbacks: [() -> Void]) {
            synchronized { deferredCallbacks.append(contentsOf: callbacks) }
        }

        fileprivate func invalidateLocked() -> [() -> Void] {
            let refreshTask = refresh?.task
            let waiters = refresh?.waiters.map { waiter in { waiter.completion(.failed) } } ?? []
            refresh = nil
            let handlers = Array(invalidationHandlers.values)
            invalidationHandlers.removeAll()
            return [{ refreshTask?.cancel() }] + handlers + waiters
        }

        fileprivate func endAuthenticationLocked() -> [() -> Void] {
            currentIdentifier = UUID()
            active = false
            return invalidateLocked()
        }
    }

    fileprivate struct Refresh {
        let id = UUID()
        let sessionID: UUID
        let accessToken: String
        let refreshToken: String?
        let refresher: TokenRefresher
        /// Reported when the refresh fails.
        let failure: AuthenticationFailure
        var waiters: [(id: UUID, completion: (RefreshOutcome) -> Void)] = []
        let task = CompositeHTTPClientTask()
    }

    /// How a refresh ended for a request that waited for it.
    fileprivate enum RefreshOutcome {
        case refreshed(Tokens)
        /// The refresh could not reach the server, and `onRefreshConnectionError` reports that.
        case connectionLost
        case failed

        var tokens: Tokens? {
            guard case .refreshed(let tokens) = self else { return nil }
            return tokens
        }
    }

    private let decoratee: HTTPClient
    private let accessTokenStorage: any Storage<String>
    private let refreshTokenStorage: any Storage<String>
    private let tokenRefresher: TokenRefresher?
    private let makeTokenRefresherForURL: ((URL) -> TokenRefresher?)?
    private let onNotAuthenticated: ((AuthenticationFailure) -> Void)?
    private let onRefreshConnectionError: ((UUID) -> Void)?
    private let enrichRequestWithToken: EnrichRequestWithToken
    private let isAuthenticated: AuthenticationPolicy
    private let session: Session

    public var authenticationSession: Session { session }

    /// `onNotAuthenticated` runs once per session, after the client has ended it and cleared both tokens.
    /// Pass `onRefreshConnectionError` to keep the session on a refresh connectivity error.
    /// The callback runs once for the shared refresh operation.
    public init(
        decoratee: HTTPClient,
        accessTokenStorage: any Storage<String>,
        refreshTokenStorage: any Storage<String>,
        tokenRefresher: TokenRefresher? = nil,
        makeTokenRefresherForURL: ((URL) -> TokenRefresher?)? = nil,
        onNotAuthenticated: ((AuthenticationFailure) -> Void)? = nil,
        onRefreshConnectionError: ((UUID) -> Void)? = nil,
        enrichRequestWithToken: @escaping EnrichRequestWithToken,
        isAuthenticated: @escaping AuthenticationPolicy,
        authenticationSession: Session = .shared
    ) {
        self.decoratee = decoratee
        self.accessTokenStorage = accessTokenStorage
        self.refreshTokenStorage = refreshTokenStorage
        self.tokenRefresher = tokenRefresher
        self.makeTokenRefresherForURL = makeTokenRefresherForURL
        self.onNotAuthenticated = onNotAuthenticated
        self.onRefreshConnectionError = onRefreshConnectionError
        self.enrichRequestWithToken = enrichRequestWithToken
        self.isAuthenticated = isAuthenticated
        self.session = authenticationSession
    }

    public func dispatch(_ request: URLRequest, completion: @escaping (HTTPClient.Result) -> Void) -> HTTPClientTask {
        // Read the token outside the session lock: other threads do not wait for this keychain read.
        // If credentials change in between, so does the identifier: `onInvalidation(of:)` below
        // then cancels this request, and it is never sent with the token read here.
        let (sessionID, isActive) = session.synchronized { (session.identifier, session.isActive) }
        let accessToken = isActive ? accessTokenStorage.get() : nil

        let task = CompositeHTTPClientTask()
        let result = AuthenticationCompletion(completion)
        let registration = session.onInvalidation(of: sessionID) { [weak task] in
            task?.cancel()
            result.finish(.failure(ServiceError.cancelled))
        }
        task.add(AuthenticationCancellation { [session] in
            session.removeInvalidationHandler(registration)
            result.finish(.failure(ServiceError.cancelled))
        })
        result.onFinish { [session, weak task] in
            session.removeInvalidationHandler(registration)
            task?.finish()
        }

        guard let accessToken, !accessToken.isEmpty else {
            // No session to send the request in: cancelled, as in `.logout` below.
            result.finish(.failure(ServiceError.cancelled))
            handleUnauthenticated(AuthenticationFailure(reason: .missingToken, sessionID: sessionID), token: accessToken)
            return task
        }
        dispatch(request, token: accessToken, sessionID: sessionID, canRefresh: true, task: task, result: result)
        return task
    }

    private func dispatch(_ request: URLRequest, token: String, sessionID: UUID, canRefresh: Bool,
                          task: CompositeHTTPClientTask, result: AuthenticationCompletion<HTTPClient.Result>) {
        guard !task.isCancelled, !result.isFinished, session.identifier == sessionID else { return }
        let child = decoratee.dispatch(enrichRequestWithToken(request, token)) { [weak self, task] response in
            guard let self, !task.isCancelled, !result.isFinished else { return }
            // Every credential change except a successful refresh (same account) replaces the
            // identifier, so the identifier alone decides whether this response still belongs to the
            // session, without a keychain read per response. 401/403 handling below compares the stored
            // token itself. Storage written outside the session is not seen here: write credentials
            // through `updateCredentials` and `invalidateCredentials`.
            guard self.session.identifier == sessionID else {
                result.finish(.failure(ServiceError.cancelled))
                return
            }
            switch response {
            case .failure:
                result.finish(response)
            case .success(let value):
                switch self.isAuthenticated(value) {
                case .authenticated:
                    result.finish(response)
                case .logout(let message):
                    // The response ends the session. Its request is cancelled like every other request of
                    // the session, so the caller shows no error of its own: `onNotAuthenticated` reports it.
                    result.finish(.failure(ServiceError.cancelled))
                    self.handleUnauthenticated(
                        AuthenticationFailure(reason: .rejected, message: message, sessionID: sessionID,
                                              response: value.response, data: value.data),
                        token: token
                    )
                case .needsRefresh(let message):
                    guard canRefresh else {
                        // Ends the session, as `.logout` does.
                        result.finish(.failure(ServiceError.cancelled))
                        self.handleUnauthenticated(
                            AuthenticationFailure(reason: .retryRejected, message: message, sessionID: sessionID,
                                                  response: value.response, data: value.data),
                            token: token
                        )
                        return
                    }
                    self.refreshToken(for: token, sessionID: sessionID, message: message, initiatingResponse: value,
                                      compositeTask: task) { [weak self, task] outcome in
                        guard let self, !task.isCancelled, !result.isFinished else { return }
                        switch outcome {
                        case .refreshed(let tokens):
                            self.dispatch(request, token: tokens.accessToken, sessionID: sessionID, canRefresh: false, task: task, result: result)
                        case .connectionLost:
                            // `onRefreshConnectionError` reports it once for every request that waited for this refresh.
                            result.finish(.failure(ServiceError.cancelled))
                        case .failed:
                            result.finish(.failure(ServiceError.internal))
                        }
                    }
                }
            }
        }
        task.add(child)
    }

    public func refreshToken(message: String? = nil, completion: ((Tokens?) -> Void)?, compositeTask: CompositeHTTPClientTask) {
        let snapshot = session.synchronized { (session.identifier, accessTokenStorage.get()) }
        refreshToken(for: snapshot.1, sessionID: snapshot.0, message: message, completion: completion, compositeTask: compositeTask)
    }

    /// `initiatingResponse` is the response that asked for the refresh. Its URL selects the refresher
    /// (see `makeTokenRefresherForURL`), and a failed refresh is reported with it.
    public func refreshToken(for accessToken: String?, sessionID: UUID? = nil, message: String? = nil,
                             initiatingResponse: (data: Data, response: HTTPURLResponse)? = nil,
                             completion: ((Tokens?) -> Void)?, compositeTask: CompositeHTTPClientTask) {
        refreshToken(for: accessToken, sessionID: sessionID, message: message, initiatingResponse: initiatingResponse,
                     compositeTask: compositeTask) { completion?($0.tokens) }
    }

    /// The refresh behind the public `refreshToken(for:...)`, which also tells why a request got no tokens.
    private func refreshToken(for accessToken: String?, sessionID: UUID?, message: String?,
                              initiatingResponse: (data: Data, response: HTTPURLResponse)?,
                              compositeTask: CompositeHTTPClientTask, completion: @escaping (RefreshOutcome) -> Void) {
        let expectedSession = sessionID ?? session.identifier
        let result = AuthenticationCompletion<RefreshOutcome>(completion)
        let waiterID = UUID()
        var start: Refresh?
        var operationID: UUID?
        var immediate: Tokens?
        var shouldComplete = false
        session.synchronized {
            guard !compositeTask.isCancelled, session.identifier == expectedSession,
                  session.isActive,
                  let current = accessTokenStorage.get(), !current.isEmpty,
                  !session.hasHandledUnauthenticated else {
                shouldComplete = true
                return
            }
            if current != accessToken {
                // Only tokens produced by this session's refresh may retry an
                // old response. A token from another login must not be used.
                if current == session.refreshedAccessToken {
                    immediate = Tokens(accessToken: current, refreshToken: refreshTokenStorage.get())
                }
                shouldComplete = true
                return
            }
            if session.refresh == nil {
                let requestRefresher = initiatingResponse?.response.url.flatMap { makeTokenRefresherForURL?($0) }
                guard let refresher = requestRefresher ?? tokenRefresher else {
                    shouldComplete = true
                    return
                }
                let operation = Refresh(
                    sessionID: expectedSession,
                    accessToken: current,
                    refreshToken: refreshTokenStorage.get(),
                    refresher: refresher,
                    failure: AuthenticationFailure(
                        reason: .refreshFailed,
                        message: message,
                        sessionID: expectedSession,
                        response: initiatingResponse?.response,
                        data: initiatingResponse?.data
                    )
                )
                session.refresh = operation
                start = operation
            }
            operationID = session.refresh?.id
            session.refresh?.waiters.append((id: waiterID, completion: { [compositeTask] outcome in
                result.finish(compositeTask.isCancelled ? .failed : outcome)
            }))
        }
        if shouldComplete {
            session.deliver([{
                guard let immediate, !compositeTask.isCancelled else { return result.finish(.failed) }
                result.finish(.refreshed(immediate))
            }])
            return
        }
        compositeTask.add(AuthenticationCancellation { [session] in
            let abandoned = session.synchronized { () -> CompositeHTTPClientTask? in
                guard session.refresh?.id == operationID else { return nil }
                session.refresh?.waiters.removeAll { $0.id == waiterID }
                guard let refresh = session.refresh, refresh.waiters.isEmpty else { return nil }
                session.refresh = nil
                return refresh.task
            }
            session.deliver([{
                abandoned?.cancel()
                result.finish(.failed)
            }])
        })
        guard let operation = start else { return }
        // Starting the refresher reads/maps the refresh credential synchronously.
        // Keep that read in the same transaction as its session snapshot.
        let refreshTask = session.synchronized { () -> HTTPClientTask? in
            guard session.refresh?.id == operation.id else { return nil }
            return operation.refresher.refreshTask { [session, accessTokenStorage, refreshTokenStorage, onNotAuthenticated, onRefreshConnectionError] response in
                Self.onMain {
                    Self.completeRefresh(operation, with: response, session: session,
                                         accessTokenStorage: accessTokenStorage, refreshTokenStorage: refreshTokenStorage,
                                         onNotAuthenticated: onNotAuthenticated, onRefreshConnectionError: onRefreshConnectionError)
                }
            }
        }
        if let refreshTask { operation.task.add(refreshTask) }
    }

    public func invalidateAuthentication(_ failure: AuthenticationFailure, accessToken: String? = nil) {
        let token = accessToken ?? session.synchronized { accessTokenStorage.get() }
        handleUnauthenticated(failure, token: token)
    }

    private static func completeRefresh(_ operation: Refresh, with response: Result<Tokens, ServiceError>,
                                        session: Session, accessTokenStorage: any Storage<String>,
                                        refreshTokenStorage: any Storage<String>, onNotAuthenticated: ((AuthenticationFailure) -> Void)?,
                                        onRefreshConnectionError: ((UUID) -> Void)?) {
        var tokens: Tokens?
        var waiters: [(id: UUID, completion: (RefreshOutcome) -> Void)] = []
        var notify = false
        var connectionFailed = false
        var invalidations: [() -> Void] = []
        var notificationSession: UUID?
        session.synchronized {
            guard session.refresh?.id == operation.id else { return }
            defer {
                if session.refresh?.id == operation.id {
                    waiters = session.refresh?.waiters ?? []
                    session.refresh = nil
                }
            }
            guard session.identifier == operation.sessionID,
                  !session.hasHandledUnauthenticated,
                  accessTokenStorage.get() == operation.accessToken,
                  refreshTokenStorage.get() == operation.refreshToken else { return }
            if case .failure(.connectivity) = response, onRefreshConnectionError != nil {
                connectionFailed = true
                return
            }
            if case .success(let refreshed) = response, !refreshed.accessToken.isEmpty {
                if let refresh = refreshed.refreshToken, !refresh.isEmpty {
                    refreshTokenStorage.set(model: refresh)
                    guard session.identifier == operation.sessionID,
                          accessTokenStorage.get() == operation.accessToken else { return }
                    if refreshTokenStorage.get() != refresh {
                        notify = clearCredentialsLocked(session: session, access: accessTokenStorage, refresh: refreshTokenStorage)
                        if notify {
                            invalidations = session.endAuthenticationLocked()
                            notificationSession = session.identifier
                        }
                        return
                    }
                }
                accessTokenStorage.set(model: refreshed.accessToken)
                guard session.identifier == operation.sessionID else { return }
                if accessTokenStorage.get() == refreshed.accessToken {
                    session.refreshedAccessToken = refreshed.accessToken
                    tokens = refreshed
                    return
                }
            }
            notify = clearCredentialsLocked(session: session, access: accessTokenStorage, refresh: refreshTokenStorage)
            if notify {
                invalidations = session.endAuthenticationLocked()
                notificationSession = session.identifier
            }
        }
        session.deliver(invalidations + [{
            if notify, session.identifier == notificationSession { onNotAuthenticated?(operation.failure) }
            let outcome = tokens.map { RefreshOutcome.refreshed($0) } ?? (connectionFailed ? .connectionLost : .failed)
            waiters.forEach { $0.completion(outcome) }
            if connectionFailed, session.identifier == operation.sessionID {
                onRefreshConnectionError?(operation.sessionID)
            }
        }])
    }

    /// WrapKit storages write synchronously only on the main thread, and the session reads
    /// tokens back right after writing them. Credential writes and session callbacks run there.
    private static func onMain(_ action: @escaping () -> Void) {
        if Thread.isMainThread {
            action()
        } else {
            DispatchQueue.main.async(execute: action)
        }
    }

    private static func clearCredentialsLocked(session: Session, access: any Storage<String>, refresh: any Storage<String>) -> Bool {
        guard !session.hasHandledUnauthenticated else { return false }
        session.hasHandledUnauthenticated = true
        let sessionID = session.identifier
        access.clear()
        guard session.identifier == sessionID else { return false }
        refresh.clear()
        return session.identifier == sessionID
    }

    private func handleUnauthenticated(_ failure: AuthenticationFailure, token: String?) {
        guard Thread.isMainThread else {
            Self.onMain { [self] in handleUnauthenticated(failure, token: token) }
            return
        }
        var invalidations: [() -> Void] = []
        var notificationSession: UUID?
        let notify = session.synchronized { () -> Bool in
            guard session.identifier == failure.sessionID, accessTokenStorage.get() == token else { return false }
            let notify = Self.clearCredentialsLocked(session: session, access: accessTokenStorage, refresh: refreshTokenStorage)
            if notify {
                invalidations = session.endAuthenticationLocked()
                notificationSession = session.identifier
            }
            return notify
        }
        session.deliver(invalidations + [{
            if notify, self.session.identifier == notificationSession { self.onNotAuthenticated?(failure) }
        }])
    }
}

final class AuthenticationCancellation: HTTPClientTask {
    private let lock = NSLock()
    private var action: (() -> Void)?

    init(_ action: @escaping () -> Void) { self.action = action }
    func resume() {}
    func cancel() {
        lock.lock()
        let callback = action
        action = nil
        lock.unlock()
        callback?()
    }
}

final class AuthenticationCompletion<Value> {
    private let lock = NSLock()
    private var completion: ((Value) -> Void)?
    private var finishAction: (() -> Void)?
    var isFinished: Bool {
        lock.lock()
        defer { lock.unlock() }
        return completion == nil
    }

    init(_ completion: @escaping (Value) -> Void) { self.completion = completion }
    func onFinish(_ action: @escaping () -> Void) {
        lock.lock()
        let finished = completion == nil
        if !finished { finishAction = action }
        lock.unlock()
        if finished { action() }
    }

    func finish(_ result: Value) {
        lock.lock()
        let callback = completion
        completion = nil
        let action = finishAction
        finishAction = nil
        lock.unlock()
        guard let callback else { return }
        action?()
        callback(result)
    }
}
