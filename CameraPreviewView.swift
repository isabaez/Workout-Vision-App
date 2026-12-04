//
//  CameraPreviewView.swift
//  SquatTracker
//
//  Created by Uriel Baez on 1/20/26.
//

import SwiftUI
import AVFoundation

struct CameraPreviewView: UIViewRepresentable {
    @ObservedObject var cameraManager: CameraManager
    
    func makeUIView(context: Context) -> VideoPreviewView {
        let view = VideoPreviewView()
        view.previewLayer.session = cameraManager.captureSession
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }
    
    func updateUIView(_ uiView: VideoPreviewView, context: Context) {
        // Update overlay with body points
        uiView.bodyPoints = cameraManager.bodyPoints
    }
}

class VideoPreviewView: UIView {
    var bodyPoints: [VNHumanBodyPoseObservation.JointName: VNRecognizedPoint] = [:] {
        didSet {
            setNeedsDisplay()
        }
    }
    
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }
    
    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // Draw skeleton overlay
        context.setStrokeColor(UIColor.green.cgColor)
        context.setLineWidth(3.0)
        
        // Convert Vision coordinates to view coordinates
        let convertedPoints = bodyPoints.mapValues { point -> CGPoint in
            // Vision uses normalized coordinates (0-1) with origin at bottom-left
            let x = point.location.x * bounds.width
            let y = (1 - point.location.y) * bounds.height
            return CGPoint(x: x, y: y)
        }
        
        // Draw joints
        context.setFillColor(UIColor.green.cgColor)
        for point in convertedPoints.values {
            context.fillEllipse(in: CGRect(x: point.x - 5, y: point.y - 5, width: 10, height: 10))
        }
        
        // Draw connections for legs (relevant for squats)
        drawConnection(context: context, points: convertedPoints, from: .leftHip, to: .leftKnee)
        drawConnection(context: context, points: convertedPoints, from: .leftKnee, to: .leftAnkle)
        drawConnection(context: context, points: convertedPoints, from: .rightHip, to: .rightKnee)
        drawConnection(context: context, points: convertedPoints, from: .rightKnee, to: .rightAnkle)
        
        // Draw torso
        drawConnection(context: context, points: convertedPoints, from: .leftHip, to: .rightHip)
        drawConnection(context: context, points: convertedPoints, from: .leftHip, to: .leftShoulder)
        drawConnection(context: context, points: convertedPoints, from: .rightHip, to: .rightShoulder)
        drawConnection(context: context, points: convertedPoints, from: .leftShoulder, to: .rightShoulder)
        
        context.strokePath()
    }
    
    private func drawConnection(
        context: CGContext,
        points: [VNHumanBodyPoseObservation.JointName: CGPoint],
        from: VNHumanBodyPoseObservation.JointName,
        to: VNHumanBodyPoseObservation.JointName
    ) {
        guard let fromPoint = points[from],
              let toPoint = points[to] else {
            return
        }
        
        context.move(to: fromPoint)
        context.addLine(to: toPoint)
    }
}

import Vision
