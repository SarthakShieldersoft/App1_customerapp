//
//  Elev8UserVC.swift
//  Stashfin
//
//  Created by Mac New on 24/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class Elev8UserVC: UIViewController {
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!

    override func viewDidLoad() {
        super.viewDidLoad()        
        // Do any additional setup after loading the view.
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Stashfin Elev8 on iOS - coming soon...", attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nUsers can currently only apply for a Stashfin Elev8 loan using an Android device. We are working hard to get this up for iOS users as well. Please download the Stashfin App on an Android device to continue your application for a Stashfin Elev8 loan.", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        staticLabel.attributedText = fullAttributedString
        
        self.buttonView.setProperties(nextBtnTitle: "Close", delegate: self)
    }
}

extension Elev8UserVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        exit(-1)
    }
}
