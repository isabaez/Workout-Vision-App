//
//  TrackingLibrary.swift
//  SquatTracker
//
//  Created by Uriel Baez on 1/20/26.
//

import Foundation

enum TrackingLibrary: String, CaseIterable, Identifiable {
    case appleVision = "Apple Vision Framework"
    case mediaPipe = "Google MediaPipe"
    case poseNet = "TensorFlow PoseNet"
    case movenet = "TensorFlow MoveNet"
    case openPose = "OpenPose"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .appleVision:
            return """
            Native iOS framework with excellent performance and privacy.
            - ✅ No external dependencies
            - ✅ On-device processing
            - ✅ Optimized for Apple Silicon
            - ✅ 19+ body points
            - ✅ Real-time tracking
            - ✅ Free
            """
        case .mediaPipe:
            return """
            Google's cross-platform ML solution.
            - ✅ 33 body landmarks
            - ✅ More detailed tracking
            - ⚠️ Requires third-party SDK
            - ⚠️ Larger app size
            - ✅ Free and open source
            """
        case .poseNet:
            return """
            TensorFlow Lite model for pose estimation.
            - ✅ 17 keypoints
            - ⚠️ Requires TensorFlow Lite
            - ⚠️ May need model conversion
            - ✅ Free and open source
            - ⚠️ Older technology
            """
        case .movenet:
            return """
            Newer TensorFlow model, faster than PoseNet.
            - ✅ 17 keypoints
            - ✅ Better performance than PoseNet
            - ⚠️ Requires TensorFlow Lite
            - ✅ Free and open source
            - ✅ Lightning and Thunder variants
            """
        case .openPose:
            return """
            Academic research project with high accuracy.
            - ✅ Very detailed (135 keypoints)
            - ❌ Not optimized for mobile
            - ❌ Computationally expensive
            - ❌ Complex integration
            - ⚠️ May not run real-time on iPhone
            """
        }
    }
    
    var pros: [String] {
        switch self {
        case .appleVision:
            return [
                "Native integration with iOS",
                "Best privacy (on-device)",
                "No additional dependencies",
                "Excellent performance",
                "Free to use",
                "Great documentation"
            ]
        case .mediaPipe:
            return [
                "More body landmarks (33 vs 19)",
                "Cross-platform if needed",
                "Active development by Google",
                "Good accuracy",
                "Free and open source"
            ]
        case .poseNet:
            return [
                "Well-documented",
                "Lightweight model",
                "Open source",
                "Good community support"
            ]
        case .movenet:
            return [
                "Faster than PoseNet",
                "Two model variants (speed vs accuracy)",
                "Modern architecture",
                "Open source"
            ]
        case .openPose:
            return [
                "Highest accuracy",
                "Most detailed tracking",
                "Well-researched"
            ]
        }
    }
    
    var cons: [String] {
        switch self {
        case .appleVision:
            return [
                "iOS-only",
                "Fewer landmarks than MediaPipe"
            ]
        case .mediaPipe:
            return [
                "External dependency",
                "Larger app size",
                "May have licensing considerations"
            ]
        case .poseNet:
            return [
                "Older technology",
                "Less accurate than newer models",
                "Requires TensorFlow Lite integration"
            ]
        case .movenet:
            return [
                "Requires TensorFlow Lite",
                "Needs model files in app bundle"
            ]
        case .openPose:
            return [
                "Not optimized for mobile",
                "Very slow on iPhone",
                "Complex integration",
                "Large model size"
            ]
        }
    }
    
    var recommendation: String {
        switch self {
        case .appleVision:
            return "⭐️ RECOMMENDED - Best choice for iOS-only app"
        case .mediaPipe:
            return "Good alternative if you need more landmarks"
        case .movenet:
            return "Consider if you need TensorFlow ecosystem"
        case .poseNet:
            return "Outdated - use MoveNet instead"
        case .openPose:
            return "❌ Not recommended for real-time mobile use"
        }
    }
}
