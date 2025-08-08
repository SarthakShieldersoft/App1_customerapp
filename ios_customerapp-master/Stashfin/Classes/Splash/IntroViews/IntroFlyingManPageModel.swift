//
//  IntroFlyingManPageModel.swift
//  Stashfin
//
//  Created by Kethan on 21/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond

class IntroFlyingManPageModel {
    let timeInterval = Observable<TimeInterval>(2)
    let title = Observable<String?>("")
    let desc = Observable<String?>("")
    let animationName = Observable<String>("man_flying")
    let bgAnimationName = Observable<String>("bg_loop")
    let animateView = Observable<Bool>(false)

    init() {
        configure()
    }

    func configure() {
        self.title.value = "fastest funds ever"
        self.desc.value = "now receive funds in less than 90 seconds \nstraight into your bank account"
    }
}
