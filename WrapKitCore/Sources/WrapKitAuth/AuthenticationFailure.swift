import Foundation

/// Why an authenticated client ended the session by itself. `onNotAuthenticated` receives it.
public struct AuthenticationFailure {
    public enum Reason {
        /// The response ends the session: the policy returned `.logout`.
        case rejected
        /// The token refresh failed. `response` is the one that started the refresh.
        case refreshFailed
        /// The request was sent again with refreshed tokens, and its response asked for a refresh once more.
        case retryRejected
        /// No access token is stored, so the request was not sent.
        case missingToken
    }

    public let reason: Reason
    /// The message of the authentication policy.
    public let message: String?
    /// The session that ended.
    public let sessionID: UUID
    /// The response that led to it, if there was one.
    public let response: HTTPURLResponse?
    /// The body of `response`.
    public let data: Data?

    public init(
        reason: Reason,
        message: String? = nil,
        sessionID: UUID,
        response: HTTPURLResponse? = nil,
        data: Data? = nil
    ) {
        self.reason = reason
        self.message = message
        self.sessionID = sessionID
        self.response = response
        self.data = data
    }
}
