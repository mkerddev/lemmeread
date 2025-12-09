//
//  OfflineBannerView.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

struct OfflineBannerView: View {
    var body: some View {
        HStack {
            Image(systemName: "wifi.slash")
                .foregroundColor(.white)
            Text("No Internet Connection")
                .font(.caption)
                .foregroundColor(.white)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.red)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    OfflineBannerView()
}
