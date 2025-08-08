//
//  SFIntroVC.swift
//  Stashfin
//
//  Created by Mac New on 30/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class SFIntroView: UIView {
    @IBOutlet weak var numberLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var additionalDescLabel: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    
    func setProperties(count: Int, title: String, description: NSAttributedString, additionalDesc: NSAttributedString? = NSAttributedString(), imageName: String) {
        numberLabel.text = "\(count)"
        numberLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        numberLabel.backgroundColor = .red
        numberLabel.setCornerRadius(radius: numberLabel.frame.size.width/2)
        
        titleLabel.text = title
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        titleLabel.textColor = .red

        descriptionLabel.attributedText = description
        descriptionLabel.sizeToFit()
        
        additionalDescLabel.attributedText = additionalDesc

        imageView.image = UIImage(named: imageName)
    }


}

class SFIntroVC: UIViewController {

    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var gotoDashboardButton: UIButton!
    @IBOutlet weak var intro1View: SFIntroView!
    @IBOutlet weak var intro2View: SFIntroView!
    @IBOutlet weak var intro3View: SFIntroView!
    @IBOutlet weak var intro4View: SFIntroView!
    @IBOutlet weak var intro5View: SFIntroView!

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "earn cashback with your Stashfin virtual card!", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }

        CommonHandler.shared().showFloatingButton()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        
        CommonHandler.shared().showFloatingButton()
    }

    private func setupView() {
            
        let flat_cashback_percentage = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .flat_cashback_percentage)
        let flat_cashback_upto_rupees = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .flat_cashback_upto_rupees).formatCurrency
        let discount_upto_percentage = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .discount_upto_percentage)
        let flat_cashback_percentage_purchase = FirebaseRemoteConfigManager.sharedInstance.string(forKey: .flat_cashback_percentage_purchase)

        var attributedString = NSMutableAttributedString().attributedText("add your own funds to your Stashfin virtual card.\n\n\n", color: .black, font:CustomFont.shared().GETFONT_REGULAR(18))
        intro1View.setProperties(count: 1, title: "add funds", description: attributedString, imageName: "sf_intro_add_funds")
        
        
        attributedString = NSMutableAttributedString().attributedText("use your virtual card for all your online purchases\n\n\n", color: .black, font:CustomFont.shared().GETFONT_REGULAR(18))
        intro2View.setProperties(count: 2, title: "use card", description: attributedString, imageName: "sf_intro_use_card")
        
        
        attributedString = NSMutableAttributedString().attributedText("· earn FLAT \(flat_cashback_percentage)% CASHBACK up to \(flat_cashback_upto_rupees) on your 1st top-up (min. top up of ₹500)\n\n· earn flat \(flat_cashback_percentage_purchase)% CASHBACK on every purchase\n\n· enjoy up to \(discount_upto_percentage)% discount on your favourite brands!", color: .black, font:CustomFont.shared().GETFONT_REGULAR(18))
        

        let fullAttributedString = NSMutableAttributedString().attributedText("\nour users save ₹ 5,500\nper year on average by using their Stashfin card", color: Color.DARK_RED, font:CustomFont.shared().GETFONT_SEMI_BOLD(15))
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        fullAttributedString.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, fullAttributedString.length))

        intro3View.setProperties(count: 3, title: "earn cashback & discounts", description: attributedString, additionalDesc: fullAttributedString, imageName: "sf_intro_cashback")
        
        
        attributedString = NSMutableAttributedString().attributedText("redeem your Stashcash against vouchers of your favourite brands", color: .black, font:CustomFont.shared().GETFONT_REGULAR(18))
        intro4View.setProperties(count: 4, title: "redeem cashback", description: attributedString, imageName: "sf_intro_redeem")
        
        
        attributedString = NSMutableAttributedString().attributedText("using the virtual card will lead to higher eligibility to get a line of credit from Stashfin", color: .black, font:CustomFont.shared().GETFONT_REGULAR(18))
        intro5View.setProperties(count: 5, title: "unlock more funds", description: attributedString, imageName: "sf_intro_unlock")
        
        
        buttonView.setProperties(nextBtnTitle: "add funds", delegate: self, isEnabled: StoredData.shared().isCardAssignedAndRegisteredForSelfFunding())

        gotoDashboardButton.setTitle("go to dashboard", for: .normal)
        gotoDashboardButton.setUnderline()
    }
    
    @IBAction func gotoDashboardAction(_ sender: UIButton) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            //Move to DashboardSFVC
            menuVC.moveToHomeVC()
        }
    }
}

extension SFIntroVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SFAddFundsVC", storyboardName: Storyboard.SELF_FUNDING), animated: true)
    }
}
