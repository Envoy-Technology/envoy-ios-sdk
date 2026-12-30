import Foundation

public struct CustomError: Error, Decodable {
    public var detail: String
    /// The HTTP status of the response, e.g. 403 when the user has used up their quota.
    public internal(set) var statusCode: Int?

    private enum CodingKeys: String, CodingKey {
        case detail
    }

    private struct ValidationError: Decodable {
        let msg: String
    }

    /// `detail` is a text, or a list of validation errors, of which the first is reported.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let text = try? container.decode(String.self, forKey: .detail) {
            detail = text
            return
        }
        guard let first = try container.decode([ValidationError].self, forKey: .detail).first else {
            throw DecodingError.dataCorruptedError(forKey: .detail, in: container, debugDescription: "No validation errors")
        }
        detail = first.msg
    }
}
