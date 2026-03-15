//
//  Constants.swift
//  Dime
//

import Foundation

enum Constants {
    enum Budget {
        static let minimum: Double  = 0
        static let maximum: Double  = 200
        static let step: Double     = 5
        static let overLabel        = "$200+"
    }

    enum Stops {
        static let minimum = 1
        static let maximum = 3
    }

    enum Animation {
        static let springSnappy  = 0.35
        static let springBouncy  = 0.5
    }

    enum Storage {
        static let savedPlansKey = "dime.savedPlans"
    }
}
