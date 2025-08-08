//
//  TrackCardRequestStatusVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 04/05/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit
import Lottie

class TrackCardRequestStatusVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var nxtButtonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfiguration()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = false
        }
    }

    private func doInitialConfiguration(){
        titleLbl.attributedText = makeAttributedString()
        nxtButtonView.setProperties(nextBtnTitle: "Go to Home", delegate: self, isEnabled: true)
    }
    
    private func makeAttributedString() -> NSMutableAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: "Thank you for submitting your request", attributes: [.font: CustomFont.shared().GETFONT_BOLD(18)]))
        fullAttributedString.append(NSAttributedString(string: "\n\nWe are looking into your request and will reach out to your registered phone number or email ID shortly.", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(18), .foregroundColor : UIColor.darkGray]))
        
        return fullAttributedString
    }
}

extension TrackCardRequestStatusVC : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC()
        }
    }
}
