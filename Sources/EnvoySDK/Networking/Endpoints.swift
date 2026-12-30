import Foundation

enum Endpoint {
    case createLink
    case prepLink
    case manageLinks
    case clearManagedLinks
    case getUerRemainingQuota(userId: String)
    case logPixelEvent
    case getUserRewards(userId: String)
    case claimUserReward
    case getUserCurrentRewards(userId: String)

    var path: String {
        switch self {
        case .prepLink:
            return "prep-link"
        case .createLink:
            return "create-link"
        case .manageLinks:
            return "manage-links"
        case .clearManagedLinks:
            return "manage-links/clear"
        case .getUerRemainingQuota(let userId):
            return "user-quota/\(Self.encoded(userId))"
        case .logPixelEvent:
            return "pixel-event"
        case .getUserRewards(let userId):
            return "user-rewards/\(Self.encoded(userId))"
        case .claimUserReward:
            return "user-rewards"
        case .getUserCurrentRewards(let userId):
            return "user-current-rewards/\(Self.encoded(userId))"
        }
    }

    /// User IDs come from the host app and can hold any character, e.g. "auth0|123".
    private static func encoded(_ userId: String) -> String {
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove("/")
        return userId.addingPercentEncoding(withAllowedCharacters: allowed) ?? userId
    }
}
