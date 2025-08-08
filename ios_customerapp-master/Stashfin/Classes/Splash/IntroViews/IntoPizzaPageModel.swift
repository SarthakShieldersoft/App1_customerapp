//
//  IntoPizzaPageModel.swift
//  Stashfin
//
//  Created by Kethan on 21/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond

class IntoPizzaPageModel {
    let timeInterval = Observable<TimeInterval>(2)
    let title = Observable<String?>("")
    let desc = Observable<String?>("")
    let animationName = Observable<String>("bg_to_pizza_latest")
    let animateView = Observable<Bool>(false)
    let dismiss = Observable(false)

    init() {
        configure()
    }

    func configure() {
        self.title.value = "pay as you use"
        self.desc.value = "now pay interest only for what you use \nwe have the best EMI options ever"
    }
}

extension IntoPizzaPageModel {

    func checkLoggedInStatusAndMove() {        
        self.dismiss.value = true
        CommonHandler.shared().navigateToScreen(id: LandingPage.NEWLOGINVC)
    }
}
