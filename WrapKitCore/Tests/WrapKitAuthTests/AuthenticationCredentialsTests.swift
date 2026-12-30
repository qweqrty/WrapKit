import Combine
import XCTest
import WrapKit
import WrapKitTestUtils

final class AuthenticationCredentialsTests: XCTestCase {
    func test_logIn_savesBothTokensAndStartsNewActiveSession() {
        let access = InMemoryStorage<String>()
        let refresh = InMemoryStorage<String>()
        let (sut, session) = makeSUT(access: access, refresh: refresh)
        sut.logOut()
        let loggedOut = session.state

        XCTAssertTrue(sut.logIn(accessToken: "access", refreshToken: "refresh"))

        XCTAssertFalse(loggedOut.isActive)
        XCTAssertEqual(access.get(), "access")
        XCTAssertEqual(refresh.get(), "refresh")
        XCTAssertTrue(session.state.isActive)
        XCTAssertNotEqual(session.state.id, loggedOut.id)
        XCTAssertEqual(session.state.id, session.identifier)
    }

    func test_logIn_runsAlongsideOnceAfterSavingTokens() {
        let access = InMemoryStorage<String>()
        let refresh = InMemoryStorage<String>()
        let (sut, _) = makeSUT(access: access, refresh: refresh)
        var alongsideCalls = 0

        sut.logIn(accessToken: "access", refreshToken: "refresh") {
            alongsideCalls += 1
            XCTAssertEqual(access.get(), "access")
            XCTAssertEqual(refresh.get(), "refresh")
        }

        XCTAssertEqual(alongsideCalls, 1)
    }

    func test_logIn_ifCurrent_whileSessionIsCurrent_logsIn() {
        let (sut, session) = makeSUT()
        let requestSession = session.state.id

        XCTAssertTrue(sut.logIn(accessToken: "access", refreshToken: "refresh", ifCurrent: requestSession))

        XCTAssertEqual(sut.accessToken(), "access")
    }

    func test_logIn_ifCurrent_afterLogout_writesNothing() {
        let access = InMemoryStorage<String>()
        let refresh = InMemoryStorage<String>()
        let (sut, session) = makeSUT(access: access, refresh: refresh)
        let requestSession = session.state.id
        sut.logOut()

        let didLogIn = sut.logIn(accessToken: "late", refreshToken: "late", ifCurrent: requestSession) {
            XCTFail("Alongside writes must not run for an ended session")
        }

        XCTAssertFalse(didLogIn)
        XCTAssertNil(access.get())
        XCTAssertNil(refresh.get())
        XCTAssertFalse(session.state.isActive)
    }

    func test_logOut_clearsTokensAndEndsSession() {
        let access = InMemoryStorage<String>()
        let refresh = InMemoryStorage<String>()
        let (sut, session) = makeSUT(access: access, refresh: refresh)
        sut.logIn(accessToken: "access", refreshToken: "refresh")
        let loggedIn = session.state

        XCTAssertTrue(sut.logOut())

        XCTAssertNil(access.get())
        XCTAssertNil(refresh.get())
        XCTAssertFalse(session.state.isActive)
        XCTAssertNotEqual(session.state.id, loggedIn.id)
        XCTAssertNil(sut.accessToken())
    }

    func test_logOut_ifCurrent_afterAnotherLogin_keepsNewSession() {
        let (sut, session) = makeSUT()
        let alertSession = session.state.id
        sut.logIn(accessToken: "other", refreshToken: "other")

        XCTAssertFalse(sut.logOut(ifCurrent: alertSession) { XCTFail("Must not clear the new session") })

        XCTAssertEqual(sut.accessToken(), "other")
        XCTAssertTrue(session.state.isActive)
    }

    func test_accessToken_isNilForEndedSessionOrEmptyToken() {
        let (sut, session) = makeSUT()
        sut.logIn(accessToken: "first", refreshToken: "refresh")
        let first = session.state.id
        XCTAssertEqual(sut.accessToken(ifCurrent: first), "first")

        sut.logIn(accessToken: "second", refreshToken: "refresh")
        XCTAssertNil(sut.accessToken(ifCurrent: first))
        XCTAssertEqual(sut.accessToken(), "second")

        sut.logIn(accessToken: "", refreshToken: "refresh")
        XCTAssertNil(sut.accessToken())
    }

    func test_hasTokens_whileLoggedInWithBothTokens() {
        let (sut, _) = makeSUT()

        sut.logIn(accessToken: "access", refreshToken: "refresh")

        XCTAssertTrue(sut.hasTokens)
    }

    func test_hasTokens_isFalseWithoutRefreshTokenOrAfterLogout() {
        let (sut, _) = makeSUT()
        sut.logIn(accessToken: "access", refreshToken: nil)
        let hasTokensWithoutRefreshToken = sut.hasTokens
        sut.logIn(accessToken: "access", refreshToken: "refresh")

        sut.logOut()

        XCTAssertFalse(hasTokensWithoutRefreshToken)
        XCTAssertFalse(sut.hasTokens)
    }

    func test_resumeSessionWithStoredTokens_afterLogout_startsSessionWithTokensStoredElsewhere() {
        let access = InMemoryStorage<String>()
        let refresh = InMemoryStorage<String>()
        let (sut, session) = makeSUT(access: access, refresh: refresh)
        sut.logOut()
        let loggedOut = session.state
        access.set(model: "extension access")
        refresh.set(model: "extension refresh")
        XCTAssertFalse(sut.hasTokens)

        XCTAssertTrue(sut.resumeSessionWithStoredTokens())

        XCTAssertTrue(session.state.isActive)
        XCTAssertNotEqual(session.state.id, loggedOut.id)
        XCTAssertEqual(sut.accessToken(), "extension access")
        XCTAssertTrue(sut.hasTokens)
    }

    func test_resumeSessionWithStoredTokens_whileLoggedIn_keepsSession() {
        let (sut, session) = makeSUT()
        sut.logIn(accessToken: "access", refreshToken: "refresh")
        let loggedIn = session.state

        XCTAssertFalse(sut.resumeSessionWithStoredTokens())

        XCTAssertEqual(session.state, loggedIn)
    }

    func test_resumeSessionWithStoredTokens_withoutBothTokens_keepsSessionEnded() {
        let access = InMemoryStorage<String>()
        let (sut, session) = makeSUT(access: access)
        sut.logOut()
        let loggedOut = session.state
        access.set(model: "extension access")

        XCTAssertFalse(sut.resumeSessionWithStoredTokens())

        XCTAssertEqual(session.state, loggedOut)
        XCTAssertNil(sut.accessToken())
    }

    func test_sessionLogInAndLogOut_ifCurrent_skipEndedSession() {
        let session = AuthenticationSession()
        let storage = InMemoryStorage<String>()
        let ended = session.state.id

        XCTAssertTrue(session.logIn { storage.set(model: "access") })
        XCTAssertTrue(session.state.isActive)
        XCTAssertFalse(session.logIn(ifCurrent: ended) { XCTFail("Must not write for an ended session") })
        XCTAssertFalse(session.logOut(ifCurrent: ended) { XCTFail("Must not clear for an ended session") })
        XCTAssertTrue(session.logOut(ifCurrent: session.state.id) { storage.clear() })

        XCTAssertFalse(session.state.isActive)
        XCTAssertNil(storage.get())
    }

    func test_onEnd_firesOnceWhenSessionEnds() {
        let (sut, session) = makeSUT()
        var calls = 0
        let observation = session.onEnd(of: session.state.id) { calls += 1 }

        sut.logOut()
        sut.logIn(accessToken: "access", refreshToken: "refresh")

        XCTAssertEqual(calls, 1)
        withExtendedLifetime(observation) {}
    }

    func test_onEnd_doesNotFireAfterCancel() {
        let (sut, session) = makeSUT()
        var calls = 0
        let observation = session.onEnd(of: session.state.id) { calls += 1 }

        observation.cancel()
        sut.logOut()

        XCTAssertEqual(calls, 0)
    }

    func test_onEnd_ofEndedSession_firesImmediately() {
        let (sut, session) = makeSUT()
        let ended = session.state.id
        sut.logOut()
        var calls = 0

        let observation = session.onEnd(of: ended) { calls += 1 }

        XCTAssertEqual(calls, 1)
        withExtendedLifetime(observation) {}
    }

    func test_decoratorWithCredentials_sendsTokenAndLogOutCancelsRequest() throws {
        let (credentials, session) = makeSUT()
        credentials.logIn(accessToken: "access", refreshToken: "refresh")
        let httpClientSpy = HTTPClientSpy()
        let sut = AuthenticatedHTTPClientDecorator(
            decoratee: httpClientSpy,
            credentials: credentials,
            enrichRequestWithToken: { request, token in
                var request = request
                request.setValue(token, forHTTPHeaderField: "Authorization")
                return request
            },
            isAuthenticated: { _ in .authenticated }
        )
        var results: [HTTPClient.Result] = []
        let url = try XCTUnwrap(URL(string: "https://example.com/api"))

        sut.dispatch(URLRequest(url: url)) { results.append($0) }.resume()
        XCTAssertEqual(httpClientSpy.requestedURLRequests.first?.value(forHTTPHeaderField: "Authorization"), "access")
        XCTAssertTrue(sut.authenticationSession === session)

        credentials.logOut()
        httpClientSpy.completes(withStatusCode: 200, data: Data())

        XCTAssertEqual(results.count, 1)
        guard case .failure(let error)? = results.first else { return XCTFail("Expected cancellation, got \(results)") }
        XCTAssertEqual(error as? ServiceError, .cancelled)
    }

    func test_tokenRefresherWithCredentials_refreshesWithStoredRefreshToken() {
        let (credentials, _) = makeSUT()
        credentials.logIn(accessToken: "access", refreshToken: "refresh")
        let sut = TokenRefresherImpl(
            credentials: credentials,
            refreshService: EchoService(),
            mapRefreshRequest: { $0 },
            mapResponseToAccess: { $0 }
        )
        var received: [Tokens] = []

        sut.refresh { if case .success(let tokens) = $0 { received.append(tokens) } }

        XCTAssertEqual(received.map(\.accessToken), ["access for refresh"])
    }

    // MARK: - Helpers

    private func makeSUT(
        access: InMemoryStorage<String> = InMemoryStorage<String>(),
        refresh: InMemoryStorage<String> = InMemoryStorage<String>()
    ) -> (credentials: AuthenticationCredentials, session: AuthenticationSession) {
        let session = AuthenticationSession()
        let credentials = AuthenticationCredentials(
            session: session,
            accessTokenStorage: access,
            refreshTokenStorage: refresh
        )
        return (credentials, session)
    }

    /// Answers a refresh request with an access token made from the refresh token it was sent.
    private struct EchoService: Service {
        func make(request: String) -> AnyPublisher<String, ServiceError> {
            Just("access for \(request)").setFailureType(to: ServiceError.self).eraseToAnyPublisher()
        }
    }
}
