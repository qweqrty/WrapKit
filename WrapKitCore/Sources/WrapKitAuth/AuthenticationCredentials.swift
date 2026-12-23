import Combine
import Foundation

/// The session that authenticated clients share. App code logs in and out through `AuthenticationCredentials`.
public typealias AuthenticationSession = AuthenticatedHTTPClientDecorator.Session

public extension AuthenticatedHTTPClientDecorator.Session {
    /// The current session and whether it is logged in, read together.
    struct State: Equatable {
        public let id: UUID
        public let isActive: Bool
    }

    var state: State {
        let snapshot = readCredentials { () }
        return State(id: snapshot.sessionID, isActive: snapshot.isActive)
    }

    /// Starts a new session with the credentials `write` stores: a login or an account switch.
    /// Requests of the previous session are cancelled and their late responses ignored.
    /// With `sessionID`, does nothing and returns `false` once that session has ended.
    @discardableResult
    func logIn(ifCurrent sessionID: UUID? = nil, _ write: () -> Void) -> Bool {
        guard let sessionID else {
            updateCredentials(write)
            return true
        }
        return updateCredentials(ifCurrent: sessionID, write)
    }

    /// Ends the session and runs `clear` to remove the stored credentials, in one step.
    /// `sessionID` works as in `logIn`.
    @discardableResult
    func logOut(ifCurrent sessionID: UUID? = nil, _ clear: () -> Void) -> Bool {
        guard let sessionID else {
            invalidateCredentials(clear)
            return true
        }
        return invalidateCredentials(ifCurrent: sessionID, clear)
    }

    /// Calls `action` once when session `id` ends: logout, another login or a failed refresh.
    /// Keep the result: cancelling or releasing it stops observing.
    func onEnd(of id: UUID, perform action: @escaping () -> Void) -> AnyCancellable {
        let registration = onInvalidation(of: id, perform: action)
        return AnyCancellable { [weak self] in self?.removeInvalidationHandler(registration) }
    }
}

/// The tokens of an authentication session: app code reads and changes them only here.
/// Logging in or out also cancels requests of the previous account and ignores their late
/// responses. Call `logIn` and `logOut` on the main thread, where WrapKit storages write
/// synchronously, so the tokens are stored when they return.
public final class AuthenticationCredentials {
    public let session: AuthenticationSession
    // Only the authenticated client and the token refresher below use the storages directly.
    fileprivate let accessTokenStorage: any Storage<String>
    fileprivate let refreshTokenStorage: any Storage<String>

    public init(
        session: AuthenticationSession = .shared,
        accessTokenStorage: any Storage<String>,
        refreshTokenStorage: any Storage<String>
    ) {
        self.session = session
        self.accessTokenStorage = accessTokenStorage
        self.refreshTokenStorage = refreshTokenStorage
    }

    /// Saves both tokens and starts a new session. A `nil` token is cleared, as `Storage.set(model:)` does.
    /// - Parameters:
    ///   - sessionID: Log in only while this session is current, e.g. the one the login request was sent in.
    ///   - alongside: Other writes of this login, made in the same step.
    /// - Returns: `false`, with nothing written, when `sessionID` is no longer current.
    @discardableResult
    public func logIn(
        accessToken: String?,
        refreshToken: String?,
        ifCurrent sessionID: UUID? = nil,
        alongside: () -> Void = {}
    ) -> Bool {
        session.logIn(ifCurrent: sessionID) {
            accessTokenStorage.set(model: accessToken)
            refreshTokenStorage.set(model: refreshToken)
            alongside()
        }
    }

    /// Clears both tokens and ends the session. Parameters work as in `logIn`.
    @discardableResult
    public func logOut(ifCurrent sessionID: UUID? = nil, alongside: () -> Void = {}) -> Bool {
        session.logOut(ifCurrent: sessionID) {
            accessTokenStorage.clear()
            refreshTokenStorage.clear()
            alongside()
        }
    }

    /// The stored access token while logged in. `nil` after logout, when no token is stored
    /// or, with `sessionID`, once that session has ended.
    public func accessToken(ifCurrent sessionID: UUID? = nil) -> String? {
        let snapshot = session.readCredentials { accessTokenStorage.get() }
        guard snapshot.isActive, sessionID == nil || sessionID == snapshot.sessionID,
              let token = snapshot.value, !token.isEmpty else { return nil }
        return token
    }

    /// Whether both tokens are stored while logged in.
    public var hasTokens: Bool {
        let snapshot = readBothTokensStored()
        return snapshot.isActive && snapshot.value
    }

    /// After a logout here, starts a session with the tokens that another process stored in the
    /// shared storages, such as an app extension that logged in. Relies on every session end
    /// clearing both tokens, as `logOut` and a rejected refresh do.
    /// - Returns: `false`, with the session unchanged, while logged in or without both tokens.
    @discardableResult
    public func resumeSessionWithStoredTokens() -> Bool {
        let snapshot = readBothTokensStored()
        guard !snapshot.isActive, snapshot.value else { return false }
        return session.logIn(ifCurrent: snapshot.sessionID) {}
    }

    private func readBothTokensStored() -> (sessionID: UUID, value: Bool, isActive: Bool) {
        session.readCredentials {
            accessTokenStorage.get()?.isEmpty == false && refreshTokenStorage.get()?.isEmpty == false
        }
    }
}

public extension AuthenticatedHTTPClientDecorator {
    /// Authenticates requests with the storages and the session of `credentials`.
    convenience init(
        decoratee: HTTPClient,
        credentials: AuthenticationCredentials,
        tokenRefresher: TokenRefresher? = nil,
        makeTokenRefresherForURL: ((URL) -> TokenRefresher?)? = nil,
        onNotAuthenticated: ((AuthenticationFailure) -> Void)? = nil,
        onRefreshConnectionError: ((UUID) -> Void)? = nil,
        enrichRequestWithToken: @escaping EnrichRequestWithToken,
        isAuthenticated: @escaping AuthenticationPolicy
    ) {
        self.init(
            decoratee: decoratee,
            accessTokenStorage: credentials.accessTokenStorage,
            refreshTokenStorage: credentials.refreshTokenStorage,
            tokenRefresher: tokenRefresher,
            makeTokenRefresherForURL: makeTokenRefresherForURL,
            onNotAuthenticated: onNotAuthenticated,
            onRefreshConnectionError: onRefreshConnectionError,
            enrichRequestWithToken: enrichRequestWithToken,
            isAuthenticated: isAuthenticated,
            authenticationSession: credentials.session
        )
    }
}

public extension TokenRefresherImpl {
    /// Refreshes with the refresh token stored in `credentials`.
    convenience init(
        credentials: AuthenticationCredentials,
        refreshService: any Service<RefreshRequest, RefreshResponse>,
        mapRefreshRequest: @escaping (String) -> RefreshRequest,
        mapResponseToAccess: ((RefreshResponse) -> String)?,
        mapResponseToRefresh: ((RefreshResponse) -> String?)? = nil
    ) {
        self.init(
            refreshTokenStorage: credentials.refreshTokenStorage,
            refreshService: refreshService,
            mapRefreshRequest: mapRefreshRequest,
            mapResponseToAccess: mapResponseToAccess,
            mapResponseToRefresh: mapResponseToRefresh
        )
    }
}
