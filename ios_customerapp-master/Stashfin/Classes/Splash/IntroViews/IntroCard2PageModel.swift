//
//  IntroCard2PageModel.swift
//  Stashfin
//
//  Created by Kethan on 21/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond
import UIKit

class IntroCard2PageModel {
    let title = Observable<String?>("")
    let desc = Observable<String?>("")
    let animateView = Observable<Bool>(false)

    init() {
        configure()
    }

    func configure() {
        self.title.value = "benefits worth ₹3,450"
        self.desc.value = "1% cashback everytime \nwelcome stashcash worth ₹1,500"
    }
}


class UnderlineTextButton: UIButton {

    override func setTitle(_ title: String?, for state: UIControl.State) {
        super.setTitle(title, for: .normal)
        self.setAttributedTitle(self.attributedString(), for: .normal)
    }

    private func attributedString() -> NSAttributedString? {
        let attributes : [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font : CustomFont.shared().GETFONT_REGULAR(16),
            NSAttributedString.Key.foregroundColor : UIColor(red: 0.0 / 255.0, green: 89.0 / 255.0, blue: 160.0 / 255.0, alpha: 1.0),
            NSAttributedString.Key.underlineStyle : NSUnderlineStyle.single.rawValue
        ]
        let attributedString = NSAttributedString(string: self.currentTitle!, attributes: attributes)
        return attributedString
    }
}


extension IntroCard2PageModel {
    func routeToWeb(vcIntro: IntroCardPage2ViewController) {
        NotificationCenter.default.post(name: NSNotification.Name("StopTimer"), object: nil, userInfo: nil)
        let vc = WebPageVC()
        vc.setData(url: "https://stashfin.com/page3", urlType: .INTRO_KNOWMORE)
        vcIntro.present(vc, animated: true, completion: nil)
    }
}
