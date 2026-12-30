#if canImport(UIKit)
import UIKit

struct ShareGiftViewState {
    var response: CreateLinkResponse?
    var error: WebError?

    private var isOutOfQuota: Bool {
        guard case .custom(let error)? = error else { return false }
        return error.statusCode == 403
    }

    var title: String {
        if isOutOfQuota {
            return "Oops, you ran out of gifts to send!"
        } else if error != nil {
            return "Something went wrong"
        } else {
            return "Send a gift"
        }
    }

    var subtitle: String {
        if isOutOfQuota {
            return "Sorry, you’ve used up all your gift links for the month."
        } else if error != nil {
            return "The gift link couldn’t be created. Please try again later."
        } else {
            return "People won’t need to download\nthe app to enjoy the video"
        }
    }

    var message: String {
        if let remainingQuota = response?.remainingQuota {
            return String(format: "%i gifts left", remainingQuota)
        }
        return ""
    }

    var isSharePossible: Bool {
        !(response?.url.isEmpty ?? true)
    }
}
#endif
