//
//  ContentView.swift
//  BucketList
//
//  Created by Aleksandr Zhazhoyan on 28.08.2025.
//

import MapKit
import SwiftUI
import LocalAuthentication

struct ContentView: View {
    let startPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 56, longitude: -3),
            span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
        )
    )
    
    @State private var mapStyle = MapStyle.standard
    @State private var viewModel = ViewModel()
    @State private var selectedPlace: Location?
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isUnlocked {
                    MapReader { proxy in
                        Map(initialPosition: startPosition) {
                            ForEach(viewModel.locations) { location in
                                Annotation(location.name, coordinate: location.coordinate) {
                                    Image(systemName: "star.circle")
                                        .resizable()
                                        .foregroundStyle(.red)
                                        .frame(width: 44, height: 44)
                                        .background(.white)
                                        .clipShape(.circle)
                                        .onLongPressGesture {
                                            viewModel.selectedPlace = location
                                        }
                                }
                            }
                        }
                        .onTapGesture { position in
//                            if let coordinate = proxy.convert(position, from: .local) {
//                                viewModel.addLocation(at: coordinate)
//                            }
                            selectedPlace = Location
                        }
                        .sheet(item: $selectedPlace) { place in
                            EditVIew(location: place) {
                                viewModel.update(location: $0)
                            }
                        }
                        .mapStyle(mapStyle)
                        .toolbar {
                            Menu("Map Style") {
                                Button("Standart") { mapStyle = .standard }
                                Button("Hybrid") { mapStyle = .hybrid }
                            }
                        }
                    }
                } else {
                    Button("Unlock Places", action: viewModel.authenticate)
                        .padding()
                        .background(.blue)
                        .foregroundStyle(.white)
                        .clipShape(.capsule)
                }
            }
            .alert("Authentication error", isPresented: $viewModel.showingAuthError) {
                Button("Ok", role: .cancel) {}
            } message: {
                Text(viewModel.authErrorMessage)
            }
            .navigationTitle("Places")
        }
    }
}

#Preview {
    ContentView()
}
