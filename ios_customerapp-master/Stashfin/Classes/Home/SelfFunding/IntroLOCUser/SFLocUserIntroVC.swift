//
//  SFLocUserIntroVC.swift
//  Stashfin
//
//  Created by Mac New on 15/07/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class SFLocUserIntroVC: UIViewController {

    struct IntroModel {
        let icon: String
        let text: NSAttributedString
    }
    
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var buttonView: NextButtonView!

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Benefits of Adding money from your Bank Account", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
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
        let rowArray = getIntroArray()
        
        for (index, item) in rowArray.enumerated() {
            let view: SFLocIntroView = .fromNib()
            stackView.addArrangedSubview(view)
            view.setProperties(iconName: item.icon, text: item.text, hideSeperator: (index == rowArray.count-1))
        }
        
        buttonView.setProperties(nextBtnTitle: "add funds", delegate: self, isEnabled: StoredData.shared().isCardAssignedAndRegisteredForSelfFunding())

    }
    
    private func getIntroArray() -> [IntroModel] {
        
        var array = [IntroModel]()
        
        array.append(IntroModel(icon: "cardpercent", text: getAttributedString(line1: "Make bigger purchases", line2: "Combine your available limit and self-funded amount to make a one-time big purchase with your Stashfin card")))
        
        array.append(IntroModel(icon: "pay-money", text: getAttributedString(line1: "Earn double cashback", line2: "Get 2x cashback - 1% cashback on your first self-funded loading & 1% cashback on every online & retail purchase")))

        array.append(IntroModel(icon: "handcard", text: getAttributedString(line1: "Get discount on EMI payments", line2: "Redeem your Stashcash against EMI payments or vouchers from your favourite brands")))

        array.append(IntroModel(icon: "incoming-money", text: getAttributedString(line1: "Enjoy big savings", line2: "Get up to 50% off or more on top brands*")))

        array.append(IntroModel(icon: "fund-transfer", text: getAttributedString(line1: "", line2: "1% cashback is valid upto to Rs. 2000 on your 1st top up (min top up of Rs. 500)")))

        return array
    }
    
    private func getAttributedString(line1: String, line2: String) -> NSAttributedString {
        let attributedString = NSMutableAttributedString()
        
        if !line1.isEmpty {
            attributedString.attributedText("\(line1)\n", color: .black, font:CustomFont.shared().GETFONT_SEMI_BOLD(18))
        }
        
        attributedString.attributedText(line2, color: .gray, font:CustomFont.shared().GETFONT_REGULAR(16))
        
        return attributedString
    }

}

extension SFLocUserIntroVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SFAddFundsVC", storyboardName: Storyboard.SELF_FUNDING), animated: true)
    }
}
