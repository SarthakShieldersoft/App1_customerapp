//
//  IntroYogaGirlPageModel.swift
//  Stashfin
//
//  Created by Kethan on 21/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond

class IntroYogaGirlPageModel {
    let timeInterval = Observable<TimeInterval>(2)
    let title = Observable<String?>("")
    let desc = Observable<String?>("")
    let bgAnimationName = Observable<String>("bg_loop")
    let animateView = Observable<Bool>(false)

    init() {
        configure()
    }

    func configure() {
        self.title.value = "most flexible credit line"
        self.desc.value = "now use as much as you need from \n₹1000 to ₹5 lakhs"
    }
}
