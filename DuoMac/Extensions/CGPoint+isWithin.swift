//
//  CGPoint+isWithin.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import Foundation

extension CGPoint {
    func isWithin(range radius: CGFloat, of target: CGPoint) -> Bool {
        let dx = target.x - self.x
        let dy = target.y - self.y
        return (dx * dx + dy * dy) <= (radius * radius)
    }
}
