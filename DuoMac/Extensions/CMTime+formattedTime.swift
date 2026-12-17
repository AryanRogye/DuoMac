//
//  CMTime+formattedTime.swift
//  DuoMac
//
//  Created by Aryan Rogye on 12/17/26.
//

import CoreMedia

extension CMTime {
    var formattedTime: String {
        // Handle invalid or indefinite times (e.g. live streams)
        guard isValid, !isIndefinite else { return "--:--" }

        let duration = Duration.seconds(seconds)

        // Automatically shows HH:MM:SS if >= 1 hour, otherwise MM:SS
        if seconds >= 3600 {
            return duration.formatted(.time(pattern: .hourMinuteSecond))
        } else {
            return duration.formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
        }
    }
}
