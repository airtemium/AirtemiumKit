//
//  Authentication.swift
//  AirtemiumKit
//
//  Created by Artem Yankovsky on 27.09.2025.
//

import Foundation
import FirebaseAuth

public class Authentification {
    public static func signInAnonymously(completion: @escaping (AuthResult?, Error?) -> Void) {
        Auth.auth().signInAnonymously { authResult, error in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let user = authResult?.user else {
                completion(nil, NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "User is nil"]))
                return
            }
            
            let result = AuthResult(
                uid: user.uid,
                isAnonymous: user.isAnonymous,
                provider: .anonymous,
                email: user.email?.lowercased()
            )
            completion(result, nil)
        }
    }
    
    public static func signInOrSignUpWithEmail(email: String, password: String, completion: @escaping (AuthResult?, Error?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { authResult, error in
            if let error = error {
                if let authError = error as NSError? {
                    print("Sign up error code: \(authError.code)")
                    print("Sign up error domain: \(authError.domain)")
                    print("Sign up error description: \(authError.localizedDescription)")
                    
                    if authError.code == 17007 {
                        print("User already exists, signing in...")
                        Auth.auth().signIn(withEmail: email, password: password) { signInResult, signInError in
                            if let signInError = signInError {
                                print("Sign in error: \(signInError.localizedDescription)")
                                completion(nil, signInError)
                                return
                            }
                            
                            guard let user = signInResult?.user else {
                                completion(nil, NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "User is nil after sign in"]))
                                return
                            }
                            
                            print("User signed in successfully: \(user.uid)")
                            let result = AuthResult(
                                uid: user.uid,
                                isAnonymous: user.isAnonymous,
                                provider: .email,
                                email: user.email?.lowercased()
                            )
                            completion(result, nil)
                        }
                    } else {
                        completion(nil, error)
                    }
                } else {
                    completion(nil, error)
                }
            } else {
                guard let user = authResult?.user else {
                    completion(nil, NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "User is nil after sign up"]))
                    return
                }
                
                print("User created successfully: \(user.uid)")
                let result = AuthResult(
                    uid: user.uid,
                    isAnonymous: user.isAnonymous,
                    provider: .email,
                    email: user.email?.lowercased()
                )
                completion(result, nil)
            }
        }
    }
    
    public static func signInWithGoogle(completion: @escaping (AuthResult?, Error?) -> Void) {
        let provider = OAuthProvider(providerID: "google.com")
        
        provider.getCredentialWith(nil) { credential, error in
            if let error = error {
                completion(nil, error)
                return
            }
            
            guard let credential = credential else {
                let error = NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to get Google credential"])
                completion(nil, error)
                return
            }
            
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    completion(nil, error)
                    return
                }
                
                guard let user = authResult?.user else {
                    let error = NSError(domain: "AuthError", code: -1, userInfo: [NSLocalizedDescriptionKey: "User is nil"])
                    completion(nil, error)
                    return
                }
                
                let result = AuthResult(
                    uid: user.uid,
                    isAnonymous: user.isAnonymous,
                    provider: .google,
                    email: user.email?.lowercased()
                )
                completion(result, nil)
            }
        }
    }
    
    public static func resetPassword(email: String, completion: @escaping (Bool, Error?) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(false, error)
            } else {
                completion(true, nil)
            }
        }
    }
    
    public static func signOut(completion: @escaping (Bool, Error?) -> Void) {
        do {
            try Auth.auth().signOut()
            completion(true, nil)
        } catch {
            completion(false, error)
        }
    }
}
