//
//  KeyboardTheme.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/16/26.
//

import SwiftUI

enum KeyboardTheme {
    case defaultTheme

    var keyboardStyle: KeyboardStyle {
        switch self {
        case .defaultTheme:
                .init(
                    backgroundColor: AnyShapeStyle(
                        EllipticalGradient(
                            colors: [
                                Color(hex: "#151517")!,
                                Color(hex: "#242529")!
                            ],
                            center: .center,
                            startRadiusFraction: 0,
                            endRadiusFraction: 0.5
                        )
                    ),
                    outerKeyBackground: AnyShapeStyle(Color(hex: "#25272C")!),
                    outerKeyStroke: AnyShapeStyle(Color.clear),
                    innerKeyBackground: AnyShapeStyle(Color(hex: "#1A1B1E")!),
                    innerKeyStroke: AnyShapeStyle(Color.white.opacity(0.05))
                )
        }
    }
}

struct KeyboardStyle {
    let backgroundColor: AnyShapeStyle
    let outerKeyBackground: AnyShapeStyle
    let outerKeyStroke: AnyShapeStyle
    let innerKeyBackground: AnyShapeStyle
    let innerKeyStroke: AnyShapeStyle
}
