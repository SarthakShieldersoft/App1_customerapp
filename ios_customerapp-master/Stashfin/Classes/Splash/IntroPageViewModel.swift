//
//  IntroPageViewModel.swift
//  PageView
//
//  Created by Kethan on 25/03/22.
//

import UIKit
import Bond

class IntroPageViewModel {
    //CASE - Set tintColor to .white when use IntroCardPageViewController, IntroCardPage2ViewController are added in orderedViewControllers
    let tintColor = Observable<UIColor>(.lightGray)
    let selectedTintColor = Observable<UIColor>(.orange)
    let hidePageControl = Observable(false)

    init() {
        configure()
    }

    func configure() {

    }
}
