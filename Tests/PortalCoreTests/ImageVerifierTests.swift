import Foundation
import Testing
@testable import PortalCore

struct ImageVerifierTests {
    @Test func matchingSHA256Succeeds() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try "hello portal".write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }

        let realHash = try ImageVerifier.sha256Hex(of: tmp)
        #expect(try ImageVerifier.verifySHA256(fileURL: tmp, expectedHex: realHash))
    }

    @Test func mismatchedSHA256Fails() throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try "hello portal".write(to: tmp, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tmp) }

        #expect(try ImageVerifier.verifySHA256(fileURL: tmp, expectedHex: "0000000000000000000000000000000000000000000000000000000000000000") == false)
    }

    @Test func validMinisignSignatureSucceeds() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let filePath = dir.appendingPathComponent("payload.bin")
        let sigURL = dir.appendingPathComponent("payload.bin.minisig")
        try MinisignFixture.payload.write(to: filePath, atomically: true, encoding: .utf8)
        try MinisignFixture.signature.write(to: sigURL, atomically: true, encoding: .utf8)

        #expect(try ImageVerifier.verifyMinisignSignature(
            fileURL: filePath, signatureFileURL: sigURL, publicKey: MinisignFixture.publicKey
        ))
    }

    @Test func tamperedFileFailsMinisignVerification() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let filePath = dir.appendingPathComponent("payload.bin")
        let sigURL = dir.appendingPathComponent("payload.bin.minisig")
        try MinisignFixture.payload.write(to: filePath, atomically: true, encoding: .utf8)
        try MinisignFixture.signature.write(to: sigURL, atomically: true, encoding: .utf8)

        // the same signature has to pass first, or a verifier that rejects
        // everything would satisfy this test.
        #expect(try ImageVerifier.verifyMinisignSignature(
            fileURL: filePath, signatureFileURL: sigURL, publicKey: MinisignFixture.publicKey
        ))

        try "tampered contents".write(to: filePath, atomically: true, encoding: .utf8)

        #expect(try ImageVerifier.verifyMinisignSignature(
            fileURL: filePath, signatureFileURL: sigURL, publicKey: MinisignFixture.publicKey
        ) == false)
    }
}
