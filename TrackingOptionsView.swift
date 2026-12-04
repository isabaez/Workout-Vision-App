//
//  TrackingOptionsView.swift
//  SquatTracker
//
//  Created by Uriel Baez on 1/20/26.
//

import SwiftUI

struct TrackingOptionsView: View {
    @ObservedObject var cameraManager: CameraManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Choose the motion tracking library for analyzing squat form.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                ForEach(TrackingLibrary.allCases) { library in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(library.rawValue)
                                    .font(.headline)
                                
                                Text(library.recommendation)
                                    .font(.caption)
                                    .foregroundStyle(library == .appleVision ? .green : .secondary)
                            }
                            
                            Spacer()
                            
                            if cameraManager.currentTrackingLibrary == library {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        
                        Text(library.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        DisclosureGroup("Details") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Pros:")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                
                                ForEach(library.pros, id: \.self) { pro in
                                    HStack(alignment: .top, spacing: 4) {
                                        Text("•")
                                        Text(pro)
                                    }
                                    .font(.caption2)
                                }
                                
                                Text("Cons:")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .padding(.top, 4)
                                
                                ForEach(library.cons, id: \.self) { con in
                                    HStack(alignment: .top, spacing: 4) {
                                        Text("•")
                                        Text(con)
                                    }
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .font(.caption)
                    }
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        cameraManager.currentTrackingLibrary = library
                    }
                }
                
                Section {
                    Text("For App Store submission, Apple Vision Framework is recommended as it has no external dependencies and provides the best privacy guarantees.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Tracking Libraries")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TrackingOptionsView(cameraManager: CameraManager())
}
