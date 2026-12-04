//
//  ContentView.swift
//  SquatTracker
//
//  Created by Uriel Baez on 1/20/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var cameraManager = CameraManager()
    @State private var showingTrackingOptions = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Camera Preview
                CameraPreviewView(cameraManager: cameraManager)
                    .ignoresSafeArea()
                
                // Overlay UI
                VStack {
                    Spacer()
                    
                    HStack(spacing: 20) {
                        // Settings for tracking library selection
                        Button {
                            showingTrackingOptions = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .padding()
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        
                        // Record button
                        Button {
                            if cameraManager.isRecording {
                                cameraManager.stopRecording()
                            } else {
                                cameraManager.startRecording()
                            }
                        } label: {
                            Circle()
                                .fill(cameraManager.isRecording ? .red : .white)
                                .frame(width: 70, height: 70)
                                .overlay {
                                    if cameraManager.isRecording {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(.white)
                                            .frame(width: 30, height: 30)
                                    }
                                }
                        }
                        
                        Spacer()
                            .frame(width: 70) // Balance the layout
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Squat Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingTrackingOptions) {
                TrackingOptionsView(cameraManager: cameraManager)
            }
        }
        .onAppear {
            cameraManager.requestPermissions()
        }
    }
}

#Preview {
    ContentView()
}
