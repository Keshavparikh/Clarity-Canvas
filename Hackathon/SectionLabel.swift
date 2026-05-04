//
//  SectionLabel.swift
//  Syllabus Survivor
//
//  Reusable uppercase label component (matches `label-caps` typography).
//

import SwiftUI

struct SectionLabel: View {
    let text: String
    var color: Color = .onSurfaceVariant

    var body: some View {
        Text(text.uppercased())
            .font(AppFont.labelCaps())
            .tracking(0.6)
            .foregroundStyle(color)
    }
}
