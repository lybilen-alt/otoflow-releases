//
//  Extensions.swift
//  KocaeliTransit
//
//  Uygulama genelinde kullanılan küçük yardımcı uzantılar.
//

import Foundation
import CoreLocation

extension String {
    /// Türkçe karaktere ve büyük/küçük harfe duyarsız arama için normalleştirir.
    /// "Ç, ş, ı, ğ" gibi karakterleri sadeleştirir.
    func normalizedForSearch() -> String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "tr_TR"))
            .replacingOccurrences(of: "ı", with: "i")
            .replacingOccurrences(of: "ş", with: "s")
            .replacingOccurrences(of: "ğ", with: "g")
            .replacingOccurrences(of: "ç", with: "c")
            .replacingOccurrences(of: "ö", with: "o")
            .replacingOccurrences(of: "ü", with: "u")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension CLLocationDistance {
    /// Mesafeyi kullanıcı dostu bir metne çevirir (örn. "350 m", "1,2 km").
    var formattedDistance: String {
        if self < 1000 {
            return "\(Int(self)) m"
        }
        let kilometers = self / 1000
        return String(format: "%.1f km", kilometers).replacingOccurrences(of: ".", with: ",")
    }
}

extension BusLine {
    /// Hattın verilen arama terimiyle eşleşip eşleşmediğini belirler.
    /// Numara, ad ve güzergâh (yön başlıkları + durak adları) üzerinden arar.
    func matches(searchTerm: String) -> Bool {
        let term = searchTerm.normalizedForSearch()
        guard !term.isEmpty else { return true }

        if number.normalizedForSearch().contains(term) { return true }
        if name.normalizedForSearch().contains(term) { return true }

        for direction in directions {
            if direction.title.normalizedForSearch().contains(term) { return true }
            for stop in direction.stops where stop.name.normalizedForSearch().contains(term) {
                return true
            }
        }
        return false
    }
}
