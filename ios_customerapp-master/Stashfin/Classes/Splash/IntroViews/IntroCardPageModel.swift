//
//  OnBoardCardCellViewModel.swift
//  Stashfin
//
//  Created by Kethan on 21/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond
import UIKit

class IntroCardPageModel {
    let title = Observable<String?>("")
    let desc = Observable<String?>("")
    let animateView = Observable<Bool>(false)

    init() {
        configure()
    }

    func configure() {
        self.title.value = "the all-in-one card"
        self.desc.value = "no joining fees, no annual fees, no hidden fees \nfree ATM withdrawals"
    }
}


extension IntroCardPageModel {
    func routeToWeb(vcIntro: IntroCardPageViewController) {
        NotificationCenter.default.post(name: NSNotification.Name("StopTimer"), object: nil, userInfo: nil)
        let vc = WebPageVC()
        vc.setData(url: "https://stashfin.com/page3", urlType: .INTRO_KNOWMORE)
        vcIntro.present(vc, animated: true, completion: nil)
    }
}
