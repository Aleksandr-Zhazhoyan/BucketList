//
//  EditViewModel.swift
//  BucketList
//
//  Created by Aleksandr Zhazhoyan on 31.08.2025.
//

import CoreLocation
import Foundation
import LocalAuthentication
import MapKit

extension EditVIew {
    @Observable
    class EditViewModel {
        
        var location: Location
        var pages = [Page]()
        
        var name: String
        var description: String
        
        init(location: Location) {
            self.location = location
            self.name = location.name
            self.description = location.description
        }
        
        func fetchNearbyPages() async -> LoadingState {
            let urlString = "https://en.wikipedia.org/w/api.php?ggscoord=\(location.latitude)%7C\(location.longitude)&action=query&prop=coordinates%7Cpageimages%7Cpageterms&colimit=50&piprop=thumbnail&pithumbsize=500&pilimit=50&wbptterms=description&generator=geosearch&ggsradius=10000&ggslimit=50&format=json"
            
            guard let url = URL(string: urlString) else {
                print("Bag URL: \(urlString)")
                return .failed
            }
            
            do{
                let (data, _) = try await URLSession.shared.data(from: url)
                let items = try JSONDecoder().decode(Result.self, from: data)
                self.pages = items.query.pages.values.sorted()
                return .loaded
            } catch {
                return .failed
            }
        }
    }
}
