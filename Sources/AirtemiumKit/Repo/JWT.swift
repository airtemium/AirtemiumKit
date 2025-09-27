//
//  JWT.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation
import CryptoKit

struct JWT {
    static func base64URLEncode(_ data: Data) -> String {
        return data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func sign(message: String, secret: String) -> String {
        let key = SymmetricKey(data: Data(secret.utf8))
        let signature = HMAC<SHA256>.authenticationCode(for: Data(message.utf8), using: key)
        return base64URLEncode(Data(signature))
    }

    static func createJWT(payload: [String: Any], secret: String, expiresIn seconds: TimeInterval) -> String? {
        let header: [String: Any] = ["alg": "HS256", "typ": "JWT"]

        // Текущее время + время жизни
        var fullPayload = payload
        fullPayload["iat"] = Int(Date().timeIntervalSince1970)
        fullPayload["exp"] = Int(Date().addingTimeInterval(seconds).timeIntervalSince1970)

        guard
            let headerData = try? JSONSerialization.data(withJSONObject: header, options: []),
            let payloadData = try? JSONSerialization.data(withJSONObject: fullPayload, options: [])
        else {
            return nil
        }

        let headerBase64 = base64URLEncode(headerData)
        let payloadBase64 = base64URLEncode(payloadData)

        let signingInput = "\(headerBase64).\(payloadBase64)"
        let signature = sign(message: signingInput, secret: secret)

        return "\(signingInput).\(signature)"
    }
}
