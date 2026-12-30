import Foundation

public struct CreateLinkResponse: Codable {
    public let url: String
    /// Nil when the link doesn't count towards the user's quota, i.e. a carousel link.
    public let remainingQuota: Int?
    /// 0 also when the link has no quota, i.e. a carousel link; use `remainingQuota` to tell them apart.
    public var userRemainingQuota: Int { remainingQuota ?? 0 }
    public let modaltitle: String?
    public let mandatoryEmail: Bool?
    public let buttonText: String?

    private enum CodingKeys: String, CodingKey {
        case url
        case remainingQuota = "userRemainingQuota"
        case modaltitle
        case mandatoryEmail
        case buttonText
    }
}
