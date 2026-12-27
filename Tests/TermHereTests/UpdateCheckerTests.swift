import Foundation
import Testing
@testable import TermHere

@Test func stableReleaseComparison() throws {
    func check(_ tag: String) throws -> UpdateChecker.Result {
        let data = try JSONEncoder().encode(["tag_name": tag])
        return try UpdateChecker.compare(installed: "0.1.2", data: data)
    }
    #expect(try check("v0.1.0") == .current)
    #expect(try check("0.1.2") == .current)
    #expect(try check("v0.1.10") == .available("0.1.10"))
    #expect(try check("1.0.0") == .available("1.0.0"))
    for tag in ["", "v1.2", "v1.2.3-beta", "v1..3", "1.2.3.4", "v1.2.-1"] {
        #expect(throws: URLError.self) { try check(tag) }
    }
    #expect(throws: DecodingError.self) {
        try UpdateChecker.compare(installed: "0.1.2", data: Data("{}".utf8))
    }
}
