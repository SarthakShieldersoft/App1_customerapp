//
//  DedupeHoldVC.swift
//  Stashfin
//
//  Created by Mac on 13/09/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class DedupeHoldVC: UIViewController {
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        //If coming from journey LandingPage THANK_YOU or THANK_YOU_LOC set header icons
        //else coming from Bill Payment - don't show headerHomeView
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        headingLabel.textColor = Color.DARK_BLUE
        descriptionLabel.textColor = .gray
        
        headingLabel.text = "you are already registered"
        descriptionLabel.text = "it seems like you are already registered with Stashfin from a different mobile number.\n\nwe have sent you a verification link on your registered mobile number and email id, please click on it to verify your profile and proceed ahead."
        
        buttonView.setProperties(nextBtnTitle: "Close", delegate: self)
    }
}

extension DedupeHoldVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        exit(-1)
    }
}
