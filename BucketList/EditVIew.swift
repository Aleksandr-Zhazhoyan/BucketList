//
//  EditVIew.swift
//  BucketList
//
//  Created by Aleksandr Zhazhoyan on 29.08.2025.
//

import SwiftUI

struct EditVIew: View {
    enum LoadingState {
        case loading, loaded, failed
    }
    
    
    @Environment(\.dismiss) var dismiss
    var location: Location
    var onSave: (Location) -> Void
    
    @State private var loadingState = LoadingState.loading
    
    @State private var vm: EditViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Place name", text: $vm.name)
                    TextField("Description", text: $vm.description)
                }
                
                Section("Nearby...") {
                    switch loadingState {
                    case .loaded:
                        ForEach(vm.pages, id: \.pageid) { page in
                            Text(page.title)
                                .font(.headline)
                            + Text(": ") +
                            Text(page.description)
                                .italic()
                        }
                    case .loading:
                        Text("Loading...")
                    case .failed:
                        Text("Failed to load nearby pages.")
                    }
                }
            }
            .navigationTitle("Place details")
            .toolbar {
                Button("Save") {
                    var newLocation = location
                    newLocation.name = vm.name
                    newLocation.description = vm.description
                    
                    onSave(newLocation)
                    dismiss()
                }
            }
            .task {
                loadingState = await vm.fetchNearbyPages()
            }
        }
    }
    
    init(location: Location, onSave: @escaping (Location) -> Void) {
        self.location = location
        self.onSave = onSave
        
        _vm = State(initialValue: EditViewModel(location: location))
    }
}

#Preview {
    EditVIew(location: .example) { _ in }
}
