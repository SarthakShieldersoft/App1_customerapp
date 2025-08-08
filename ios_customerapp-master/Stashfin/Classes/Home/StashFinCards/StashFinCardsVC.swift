//
//  StashfinCardsVC.swift
//  Stashfin
//
//  Created by Mac Mini on 04/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class StashFinCardsVC: UIViewController {
    
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var physicalCardView: UIView!
    @IBOutlet weak var phCardTitleLabel: UILabel!
    @IBOutlet weak var phCardDescriptionLabel: UILabel!
    @IBOutlet weak var phButton: UIButton!
    @IBOutlet weak var phMsgLabel: UILabel!
    @IBOutlet weak var phButtonHeight: NSLayoutConstraint!
    
    @IBOutlet weak var virtualCardView: UIView!
    @IBOutlet weak var virtualCardImageView: UIImageView!
    
    @IBOutlet weak var vCardTitleLabel: UILabel!
    @IBOutlet weak var vCardDescriptionLabel: UILabel!
    @IBOutlet weak var vButton: UIButton!
    @IBOutlet weak var vMsgLabel: UILabel!
    @IBOutlet weak var vButtonHeight: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        Webservices.shared().getCardDetailsFromServer { isSuccess in
            self.updateCardStatus()
        }
        showCVP()
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Stashfin Cards")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func showCVP(){
        let vc = WebPageVC()
        vc.setData(url: "https://static.stashfin.com/images/cvp.png", urlType: .CVP)
        CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
    }
    
    private func setupView() {
        
#if SENTINEL
        cardImageView.image = UIImage(named: "Card _physical1")
        virtualCardImageView.image = UIImage(named: "virtual_card_Army")
#endif
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        physicalCardView.layer.cornerRadius = 10
        virtualCardView.layer.cornerRadius = 10
        
        phCardTitleLabel.text = "Physical Card"
        phCardDescriptionLabel.text = "The Stashfin Credit Line card is a prepaid card. You can load money on the card from your approved line of credit. The amount which is loaded on the card gets converted into EMIs."
        
        phCardTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        phCardDescriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        phMsgLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        phMsgLabel.textColor = Color.DARK_RED
        
        vCardTitleLabel.text = "Virtual Card"
        vCardDescriptionLabel.text = "The Stashfin Virtual Card is an add-on card issued on your primary Stashfin card. Activate your Virtual Card now to transact online using funds from your approved credit limit."
        
        vCardTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        vCardDescriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        vMsgLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        vMsgLabel.textColor = Color.DARK_RED
        
        virtualCardView.isHidden = true
    }
    
    private func setButtonProperty(button: UIButton, title: String = "") {
        button.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = Color.DARK_RED
        button.layer.cornerRadius = 20
        button.setTitle(title, for: .normal)
    }
    
    func updateCardStatus(){
        
        if StoredData.shared().hasCard(vendorType: .NEW_OLD, cardType: .Physical) {
            if StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Physical) {
                setButtonProperty(button: phButton, title: "Your card is already registered")
                phButton.isEnabled = false
            }
            else if !StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Physical), StoredData.shared().isCardOTPVerified(vendorType: .NEW_OLD, cardType: .Physical) {
                phButtonHeight.constant = 0
                phMsgLabel.text = "Your card activation is under process, it will activate soon!"
                phMsgLabel.textColor = Color.DARK_RED
            }
            else if !StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Physical), !StoredData.shared().isCardOTPVerified(vendorType: .NEW_OLD, cardType: .Physical) {
                setButtonProperty(button: phButton, title: "Activate")
            }
        }
        else {
            if let custID = StoredData.shared().getCustomerID() {
                let key = "\(UserDefaultKey.CARD_REQUESTED)_\(custID)"
                
                if let requested = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? Bool, requested == true {
                    setButtonProperty(button: phButton, title: "Check Status")
                }
                else {
                    setButtonProperty(button: phButton, title: "Send Request")
                }
            }
        }
        
        if StoredData.shared().hasCard(vendorType: .NEW_OLD, cardType: .Virtual) {
            virtualCardView.isHidden = false
            
            if StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Virtual) {
                setButtonProperty(button: vButton, title: "Your card is already registered")
                vButton.isEnabled = false
            }
            else if !StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Virtual), StoredData.shared().isCardOTPVerified(vendorType: .NEW_OLD, cardType: .Virtual) {
                vButtonHeight.constant = 0
                vMsgLabel.text = "Your card activation is under process, it will activate soon!"
                vMsgLabel.textColor = Color.DARK_RED
            }
            else if !StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Virtual), !StoredData.shared().isCardOTPVerified(vendorType: .NEW_OLD, cardType: .Virtual) {
                setButtonProperty(button: vButton, title: "Activate")
            }
        }
    }
    
    @IBAction func pCardButtonClicked(_ sender: Any) {
        CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RequestForCard", storyboardName: Storyboard.HOME), animated: true)
    }
    
    @IBAction func vCardButtonClicked(_ sender: Any) {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "CardActivationIntroVC") as? CardActivationIntroVC {
            vc.setData(cardType: .Virtual)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
    
    
}
