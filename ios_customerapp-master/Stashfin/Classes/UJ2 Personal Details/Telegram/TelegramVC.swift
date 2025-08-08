//
//  TelegramVC.swift
//  Stashfin
//
//  Created by Mac Mini on 08/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class TelegramVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var askLaterButton: UIButton!
    
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2DescTextView: NonSelectableLinkTextView!
    @IBOutlet weak var step3DescLabel: UILabel!
    @IBOutlet weak var step4DescLabel: UILabel!
    @IBOutlet weak var step5DescLabel: UILabel!
    
    private var textPopupView: CustomPopupView!
    private var response: [String : Any]?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headingLabel.text = "Join us on Telegram"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.text = """
        Get live updates for your application and exciting offers only on Telegram
        """
        step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step4DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step5DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        step1DescLabel.text = "Download the Telegram App"
        let step2AttributedString = NSMutableAttributedString()
        
        step2AttributedString.append(NSAttributedString(string: "Find us as @StashFinBot on Telegram or simply ",
                                                               attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        
        step2AttributedString.append(NSAttributedString(string: "click here",
                                                               attributes:[.link: URL(string: ServiceUrl.TELEGRAM_BOT_URL)!,
                                                                           .font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        
        step2DescTextView.setProperties(attributedText: step2AttributedString)

        let step3AttributedString = NSMutableAttributedString()
        
        step3AttributedString.append(NSAttributedString(string: "'Subscribe' ",
                                                               attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
        
        step3AttributedString.append(NSAttributedString(string: "to our Channel",
                                                               attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        step3DescLabel.attributedText = step3AttributedString
        step4DescLabel.text = "Enter your registered mobile number"
        step5DescLabel.text = "Verify the OTP received"
        
        buttonView.setProperties(nextBtnTitle: "I have verified my OTP", delegate: self)
        
        askLaterButton.setTitle("Ask Me Later", for: .normal)
        askLaterButton.setUnderline()
    }
    
    private func showPopup() {
        if self.textPopupView == nil
        {
            let msg = "<html><body><p>Your OTP has been successfully verified. You are now connected with us on Telegram. Stay tuned to receive latest updates, special offers and much more!</p></body></html>"
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Thank You!", message: msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "thankyou_round", showNextButton: true, nextButtonTitle: "Continue")
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    @IBAction func askLaterButtonAction(_ sender: Any) {
        let param: [String: Any] = ["mode" : "telegram_skip"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension TelegramVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let param: [String: Any] = ["mode" : "check_telegram_status"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["registration_status"] as? Int, status == 0 {
                    CommonAlert.shared().showAlert(message: "You have still not verified the OTP on Telegram. Please connect with us on Telegram")
                }
                else {
                    self.response = dictionary
                    self.showPopup()
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension TelegramVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        if let page = self.response?["landing_page"] as? String {
            CommonHandler.shared().navigateToScreen(id: page, response: self.response)
        }
    }
}

