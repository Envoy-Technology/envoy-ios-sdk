import XCTest
@testable import EnvoySDK

/// Answers the requests of `URLSession.shared` while registered.
private final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var status = 200
    nonisolated(unsafe) static var body = ""
    nonisolated(unsafe) static var lastURL: URL?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lastURL = request.url
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(Self.body.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class NetworkingTests: XCTestCase {
    private let client = WebClient(baseURL: "https://api.example/partner/")
    private let request = CreateLinkRequest(autoplay: nil,
                                            contentSetting: .init(contentType: "VIDEO",
                                                                  contentName: "Name",
                                                                  contentDescription: "Description"),
                                            sharerId: "sharer-1")

    override func setUp() {
        super.setUp()
        URLProtocol.registerClass(StubURLProtocol.self)
    }

    override func tearDown() {
        URLProtocol.unregisterClass(StubURLProtocol.self)
        super.tearDown()
    }

    private func createLink(status: Int, body: String) -> (CreateLinkResponse?, WebError?) {
        StubURLProtocol.status = status
        StubURLProtocol.body = body
        let done = expectation(description: "completed")
        nonisolated(unsafe) var result: (CreateLinkResponse?, WebError?)
        CreateLinkService(client: client, apiKey: "key").createLink(request: request) {
            result = ($0, $1)
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        return result
    }

    func testCreateLink_ofACarousel_succeedsWithoutQuota() {
        let (response, error) = createLink(status: 200, body: #"{"url":"https://envoy.is/l/abc","user_remaining_quota":null}"#)

        XCTAssertNil(error)
        XCTAssertEqual(response?.url, "https://envoy.is/l/abc")
        XCTAssertNotNil(response)
        XCTAssertNil(response?.remainingQuota)
        XCTAssertEqual(response?.userRemainingQuota, 0)
    }

    func testCreateLink_reportsTheRemainingQuota() {
        let (response, _) = createLink(status: 200, body: #"{"url":"https://envoy.is/l/abc","user_remaining_quota":3}"#)

        XCTAssertEqual(response?.remainingQuota, 3)
        XCTAssertEqual(response?.userRemainingQuota, 3)
    }

    func testValidationError_reportsItsMessage() {
        let (_, error) = createLink(status: 422, body: #"{"detail":[{"msg":"Field required","type":"missing","loc":["body","sharer_id"]}],"body":{}}"#)

        XCTAssertEqual(error?.message, "Field required")
    }

    func testShareScreen_tellsAnExhaustedQuotaFromOtherErrors() {
        let (_, quotaError) = createLink(status: 403, body: #"{"detail":"User 1 has exhausted this month quota: 5"}"#)
        let (_, serverError) = createLink(status: 500, body: "")

        XCTAssertEqual(quotaError?.message, "User 1 has exhausted this month quota: 5")
        XCTAssertEqual(ShareGiftViewState(error: quotaError).title, "Oops, you ran out of gifts to send!")
        XCTAssertEqual(ShareGiftViewState(error: serverError).title, "Something went wrong")
        XCTAssertEqual(ShareGiftViewState().title, "Send a gift")
    }

    func testPrepLink_succeedsWithTheNullTheAPISends() {
        StubURLProtocol.status = 200
        StubURLProtocol.body = "null"
        let done = expectation(description: "completed")
        PrepLinkService(client: client, apiKey: "key").prepLink(request: PrepLinkRequest(url: "https://news.example/1")) { response, error in
            XCTAssertNotNil(response)
            XCTAssertNil(error)
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
    }

    func testUserId_isPercentEncodedAsOnePathSegment() {
        func url(_ userId: String) -> String {
            URL(baseUrl: "https://api.example/partner/",
                resource: Resource<EmptyResponse>(path: Endpoint.getUerRemainingQuota(userId: userId).path)).absoluteString
        }

        XCTAssertEqual(url("user-1"), "https://api.example/partner/user-quota/user-1")
        XCTAssertEqual(url("a@b.c"), "https://api.example/partner/user-quota/a@b.c")
        XCTAssertEqual(url("auth0|123"), "https://api.example/partner/user-quota/auth0%7C123")
        XCTAssertEqual(url("a b"), "https://api.example/partner/user-quota/a%20b")
        XCTAssertEqual(url("50%"), "https://api.example/partner/user-quota/50%25")
        XCTAssertEqual(url("a/b?c#d"), "https://api.example/partner/user-quota/a%2Fb%3Fc%23d")
    }

    func testShareScreenInteractor_completesOnTheMainThread() {
        StubURLProtocol.status = 200
        StubURLProtocol.body = #"{"url":"https://envoy.is/l/abc","user_remaining_quota":3}"#
        let interactor = ShareGiftInteractor(createLinkService: CreateLinkService(client: client, apiKey: "key"), request: request)
        let done = expectation(description: "completed")
        interactor.getCreateLink(request: request) { _, _ in
            XCTAssertTrue(Thread.isMainThread)
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
    }
}
