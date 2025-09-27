// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import FirebaseCore

public class AirtemiumKit {
    
    public static func configureFirebase(filePath: String) {
        if let fileopts = FirebaseOptions(contentsOfFile: filePath) {
            print("*** FirebaseOptions CONFIGURED")
            FirebaseApp.configure(options: fileopts)
        }
    }

}
