//
//  RequestForCard.swift
//  Stashfin
//
//  Created by Mac on 13/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class RequestForCard: UIViewController {
    
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var scrollView: UIScrollView!
    
    @IBOutlet weak var staticView1: UIView!
    @IBOutlet weak var staticView2: UIView!
    @IBOutlet weak var staticView3: UIView!
    @IBOutlet weak var staticView4: UIView!
    
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var staticLabel3: UILabel!
    @IBOutlet weak var staticLabel4: UILabel!
    
    @IBOutlet weak var buttonViewTopMargin: NSLayoutConstraint!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var trackCardButton: UIButton!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.REQUEST_CARD.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Physical Card", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        #if SENTINEL
        cardImageView.image = UIImage(named: "army_card")
        #endif
        self.view.backgroundColor = Color.LIGHTER_GRAY

        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        let font = CustomFont.shared().GETFONT_REGULAR(17)
        let smallFont = CustomFont.shared().GETFONT_REGULAR(17)
        
        titleLabel.font = boldFont
        descriptionLabel.font = font
        
        titleLabel.text = "Enjoy the power of instant money with Stashfin Credit Line Card"
        
        staticLabel1.font = smallFont
        staticLabel2.font = smallFont
        staticLabel3.font = smallFont
        staticLabel4.font = smallFont
        
        trackCardButton.setTitle("Track your Physical Card", for: .normal)
        trackCardButton.setUnderline()

        setContent()
    }
    
    private func setContent() {
        
        if StoredData.shared().hasCard(vendorType: .NEW_OLD, cardType: .Physical)
        {
            trackCardButton.isHidden = false

            buttonViewTopMargin.constant = 20

            if !StoredData.shared().isCardRegistered(vendorType: .NEW_OLD, cardType: .Physical), !StoredData.shared().isCardOTPVerified(vendorType: .NEW_OLD, cardType: .Physical)
            {
                if let statusID = StoredData.shared().getShippingDetails(vendorType: .NEW_OLD)?.courier_status_id?.get(), !statusID.isEmpty
                {
                    if statusID == "1" {
                        descriptionLabel.text = "Your card has been dispatched via our courier partner, you should receive the card within 3 working days"
                        hideStackView()
                        buttonView.isHidden = false
                        buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self, tag: 101)
                        scrollView.scrollToTop(animated: false)
                    }
                    else if statusID == "2" {
                        descriptionLabel.text = "Your card has been successfully delivered, please activate the card to access your funds"
                        hideStackView()
                        buttonView.isHidden = false
                        buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self, tag: 101)
                        scrollView.scrollToTop(animated: false)
                    }
                    else {
                        showElseContent()
                        buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self, tag: 101)
                    }
                }
                else {
                    descriptionLabel.text = ""
                    hideStackView()
                    buttonView.isHidden = false
                    buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self, tag: 101)
                    scrollView.scrollToTop(animated: false)
                }
            }
            else {
                descriptionLabel.text = "Your card will be dispatched soon, you will be notified once your card is dispatched"
                hideStackView()
                buttonView.isHidden = false
                buttonView.setProperties(nextBtnTitle: "Activate Card", delegate: self, tag: 101)
                scrollView.scrollToTop(animated: false)
            }
        }
        else {
            trackCardButton.isHidden = true

            if let custID = StoredData.shared().getCustomerID() {
                let key = "\(UserDefaultKey.CARD_REQUESTED)_\(custID)"
                
                if let requested = CommonUtils.shared().getDataFromSecretUserDefault(key: key) as? Bool, requested == true {
                    descriptionLabel.text = "Your card will be dispatched soon, you will be notified once your card is dispatched"
                    hideStackView()
                    scrollView.scrollToTop(animated: false)
                    
                    buttonView.isHidden = false
                    buttonView.setProperties(nextBtnTitle: "Request in progress")
                    buttonView.isUserInteractionEnabled = false
                    buttonView.nextButton.setTitleColor(Color.DARK_RED, for: .normal)
                    buttonView.nextButton.backgroundColor = .clear
                }
                else {
                    showElseContent()
                    buttonView.setProperties(nextBtnTitle: "Request For Card", delegate: self, tag: 100)
                }
            }
        }
    }
    
    private func hideStackView() {
        staticView1.isHidden = true
        staticView2.isHidden = true
        staticView3.isHidden = true
        staticView4.isHidden = true
        
        buttonViewTopMargin.constant = 140
    }
    
    private func showElseContent() {
        descriptionLabel.text = "The Stashfin Credit Line Card is a prepaid card. You can load money on the card from your approved line of credit. The amount which is loaded on the card is converted into EMIs"
        
        staticLabel1.text = "Get a personal loan in 90 seconds on the Card anytime, anywhere"
        staticLabel2.text = "No Annual Fee, ever"
        staticLabel3.text = "Use anywhere: online or offline. Free ATM withdrawals"
        staticLabel4.text = "Convert your Purchases into EMIs"
    }
    
    @IBAction func trackCardButtonClicked(_ sender: Any) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_TRACK_CARD) {
            menuVC.tableCellTapAction(index: index)
        }
        else {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "TrackCardVC") as? TrackCardVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
    
    private func requestCardService() {
        let param: [String: Any] = ["mode" : "requestForCardLoggedCustomer"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let custID = StoredData.shared().getCustomerID() {
                let key = "\(UserDefaultKey.CARD_REQUESTED)_\(custID)"
                CommonUtils.shared().saveData(value: true, key: key)
            }
            
            self.setContent()
            
            //Refresh Dashboard Card
            if let vc = CommonUtils.shared().getSpecificVC(targetClass: DashboardVC.self, navController: CommonHandler.shared().currentNavController) as? DashboardVC
            {
                vc.setupCardCarouselData()
            }
            
            //Refresh StashFinCardsVC Card Status
            if let vc = CommonUtils.shared().getSpecificVC(targetClass: StashFinCardsVC.self, navController: CommonHandler.shared().currentNavController) as? StashFinCardsVC
            {
                vc.updateCardStatus()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showActivationIntro() {
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "CardActivationIntroVC") as? CardActivationIntroVC {
            vc.setData(cardType: .Physical)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}

extension RequestForCard: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == 100 {
            requestCardService()
        }
        else {
            showActivationIntro()
        }
    }
    
}
