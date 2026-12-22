import Foundation
import Testing
@testable import ClaudeUsage

/// A temporary failure used to show "Login expired" just like a dead login.
@Suite struct TokenRefreshErrorTests {
    @Test(arguments: [400, 401, 403])
    func rejectedLoginNeedsTheUser(_ status: Int) {
        guard case TokenError.refreshRejected(status) = TokenManager.refreshError(status: status, retryAfter: nil) else {
            Issue.record("HTTP \(status) should mean the login was rejected"); return
        }
    }

    @Test(arguments: [0, 408, 500, 503, 529])
    func temporaryFailureDoesNot(_ status: Int) {
        guard case TokenError.refreshUnavailable(status) = TokenManager.refreshError(status: status, retryAfter: nil) else {
            Issue.record("HTTP \(status) should be a temporary failure"); return
        }
    }

    @Test func rateLimitBacksOffLikeTheUsageEndpoint() {
        guard case UsageAPIError.rateLimited(let retryAfter) = TokenManager.refreshError(status: 429, retryAfter: "120") else {
            Issue.record("HTTP 429 should be a rate limit"); return
        }
        #expect(retryAfter == 120)
    }
}
