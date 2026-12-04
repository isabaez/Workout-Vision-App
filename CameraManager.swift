//
//  CameraManager.swift
//  SquatTracker
//
//  Created by Uriel Baez on 1/20/26.
//

import AVFoundation
import Vision
import SwiftUI

@MainActor
class CameraManager: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var currentTrackingLibrary: TrackingLibrary = .appleVision
    @Published var bodyPoints: [VNHumanBodyPoseObservation.JointName: VNRecognizedPoint] = [:]
    @Published var permissionGranted = false
    
    let captureSession = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var movieOutput = AVCaptureMovieFileOutput()
    private let videoOutputQueue = DispatchQueue(label: "VideoOutputQueue")
    
    // Vision framework request
    private var bodyPoseRequest = VNDetectHumanBodyPoseRequest()
    
    override init() {
        super.init()
        setupBodyPoseRequest()
    }
    
    func requestPermissions() {
        Task {
            let cameraStatus = AVCaptureDevice.authorizationStatus(for: .video)
            
            switch cameraStatus {
            case .authorized:
                permissionGranted = true
                await setupCaptureSession()
            case .notDetermined:
                if await AVCaptureDevice.requestAccess(for: .video) {
                    permissionGranted = true
                    await setupCaptureSession()
                }
            default:
                permissionGranted = false
            }
        }
    }
    
    private func setupCaptureSession() async {
        captureSession.beginConfiguration()
        
        // Set preset for quality
        captureSession.sessionPreset = .high
        
        // Setup camera input
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              captureSession.canAddInput(videoInput) else {
            captureSession.commitConfiguration()
            return
        }
        
        captureSession.addInput(videoInput)
        
        // Setup video output for pose detection
        videoOutput.setSampleBufferDelegate(self, queue: videoOutputQueue)
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        // Setup movie output for recording
        if captureSession.canAddOutput(movieOutput) {
            captureSession.addOutput(movieOutput)
        }
        
        captureSession.commitConfiguration()
        
        // Start session on background thread
        Task.detached { [weak self] in
            self?.captureSession.startRunning()
        }
    }
    
    private func setupBodyPoseRequest() {
        bodyPoseRequest = VNDetectHumanBodyPoseRequest { [weak self] request, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Body pose detection error: \(error)")
                return
            }
            
            guard let observations = request.results as? [VNHumanBodyPoseObservation],
                  let observation = observations.first else {
                return
            }
            
            Task { @MainActor in
                self.processBodyPoseObservation(observation)
            }
        }
    }
    
    private func processBodyPoseObservation(_ observation: VNHumanBodyPoseObservation) {
        guard let recognizedPoints = try? observation.recognizedPoints(.all) else {
            return
        }
        
        // Filter for confident points
        let confidentPoints = recognizedPoints.filter { $0.value.confidence > 0.5 }
        bodyPoints = confidentPoints
        
        // Analyze squat form
        analyzeSquatForm(points: confidentPoints)
    }
    
    private func analyzeSquatForm(points: [VNHumanBodyPoseObservation.JointName: VNRecognizedPoint]) {
        // Example: Calculate knee angle for squat depth
        guard let leftHip = points[.leftHip],
              let leftKnee = points[.leftKnee],
              let leftAnkle = points[.leftAnkle] else {
            return
        }
        
        let kneeAngle = calculateAngle(
            point1: leftHip.location,
            vertex: leftKnee.location,
            point2: leftAnkle.location
        )
        
        // You can use this angle to determine squat depth
        // Typically, parallel squat is around 90 degrees
        print("Knee angle: \(kneeAngle)°")
    }
    
    private func calculateAngle(point1: CGPoint, vertex: CGPoint, point2: CGPoint) -> Double {
        let vector1 = CGPoint(x: point1.x - vertex.x, y: point1.y - vertex.y)
        let vector2 = CGPoint(x: point2.x - vertex.x, y: point2.y - vertex.y)
        
        let dot = vector1.x * vector2.x + vector1.y * vector2.y
        let magnitude1 = sqrt(vector1.x * vector1.x + vector1.y * vector1.y)
        let magnitude2 = sqrt(vector2.x * vector2.x + vector2.y * vector2.y)
        
        let cosAngle = dot / (magnitude1 * magnitude2)
        let angle = acos(cosAngle) * 180 / .pi
        
        return angle
    }
    
    func startRecording() {
        guard !isRecording else { return }
        
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("mov")
        
        movieOutput.startRecording(to: tempURL, recordingDelegate: self)
        isRecording = true
    }
    
    func stopRecording() {
        guard isRecording else { return }
        
        movieOutput.stopRecording()
        isRecording = false
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard currentTrackingLibrary == .appleVision else { return }
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        
        do {
            try handler.perform([bodyPoseRequest])
        } catch {
            print("Failed to perform body pose request: \(error)")
        }
    }
}

// MARK: - AVCaptureFileOutputRecordingDelegate

extension CameraManager: AVCaptureFileOutputRecordingDelegate {
    nonisolated func fileOutput(
        _ output: AVCaptureFileOutput,
        didFinishRecordingTo outputFileURL: URL,
        from connections: [AVCaptureConnection],
        error: Error?
    ) {
        if let error = error {
            print("Recording error: \(error)")
            return
        }
        
        // Save to Photos library
        Task {
            await saveVideoToLibrary(url: outputFileURL)
        }
    }
    
    private func saveVideoToLibrary(url: URL) async {
        // TODO: Implement saving to Photos library with PHPhotoLibrary
        print("Video saved to: \(url)")
    }
}
