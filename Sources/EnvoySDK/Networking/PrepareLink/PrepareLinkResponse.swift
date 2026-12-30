import Foundation

/// Passed to the completion when the content was accepted. The API sends no content, so the fields are empty.
public struct PrepLinkResponse: Codable {
    public let msg: String
    public let type: String
    public let loc: [String]
}
