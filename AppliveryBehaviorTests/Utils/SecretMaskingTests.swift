import Foundation
import Testing
@testable import Applivery

struct SecretMaskingTests {
    @Test(arguments: [
        ("1234567890abcdef", "1234*****cdef"),
        ("1234567890abcde", "*****"),
        ("", "*****")
    ])
    func testMasked(value: String, expected: String) {
        #expect(value.masked == expected)
    }

    @Test
    func testMaskedLogHidesSecretsAtAnyLevel() {
        let json = #"{"status":true,"data":{"bearer":"1234567890abcdef","member":{"email":"user@applivery.com"}},"list":[{"token":"abcdef1234567890"}],"payload":{"password":"a-very-long-password"}}"#
        let log = Data(json.utf8).maskedLog
        #expect(log.contains("1234*****cdef"))
        #expect(log.contains("abcd*****7890"))
        #expect(log.contains("user@applivery.com"))
        #expect(!log.contains("1234567890abcdef"))
        #expect(!log.contains("abcdef1234567890"))
        #expect(!log.contains("a-ve"))
    }

    @Test
    func testMaskedLogKeepsNonJSON() {
        #expect(Data("Bad gateway".utf8).maskedLog == "Bad gateway")
    }
}
