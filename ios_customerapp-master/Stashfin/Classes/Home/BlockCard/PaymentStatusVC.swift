//
//  PaymentStatusVC.swift
//  Stashfin
//
//  Created by Mac New on 18/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PaymentStatusVC: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var headerImageView: UIImageView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var staticLabel: UILabel!
    
    private let TAG_TRACK_CARD      = 1000
    private let TAG_CHECK_STATUS    = 1001
    private let TAG_TRY_AGAIN       = 1002
    
    var isPaymentSuccess = true
    private var addressID: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        if isPaymentSuccess {
            checkCardPaymentStatusService()
        }
        else {
            setPaymentStatus("processing")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.BLOCK_CARD_PAYMENT_STATUS.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Payment Status" , showBack: true , showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(addressID: String? = nil) {
        self.addressID = addressID
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        containerView.setCornerRadius()
        containerView.setShadow()
        
        staticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
    }
    
    private func setText(title: String, substring: String) {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: title, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\n\(substring)\n\n\n\n", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        titleLabel.attributedText = fullAttributedString
    }
    
    private func setPaymentStatus(_ status: String) {
        
        if status == "paid" {
            headerImageView.image = UIImage(named: "thankyou_round")
            
            setText(title: "Payment Received", substring: "Your request for a new Stashfin Credit Line Card has been noted. Once your card is dispatched, you will receive a text message with tracking details. You shall receive the card within 3 working days at the confirmed address. You can check the status of your card by clicking on the Track Your Card button below or from the main screen.")
            
            buttonView.setProperties(nextBtnTitle: "Track Your Card", delegate: self, tag: TAG_TRACK_CARD)
        }
        else if status == "failed" {
            headerImageView.image = UIImage(named: "payment_failed")
            
            setText(title: "Payment Failed", substring: "Your payment for Stashfin Credit Line Card has been failed. You can retry your payment to process your request.")
            
            buttonView.setProperties(nextBtnTitle: "Please try again", delegate: self, tag: TAG_TRY_AGAIN)
            
            staticLabel.text = "\n\n*If the amount has been debited from your account then it will be refunded to your account within 72 hours\n\n"
        }
        else if status == "processing" {
            headerImageView.image = UIImage(named: "payment_processing")
            
            setText(title: "Payment Processing", substring: ">Your payment for Stashfin Credit Line Card is under process. You shall receive the card within 3 working days once your payment get processed.")
            
            buttonView.setProperties(nextBtnTitle: "Check Status", delegate: self, tag: TAG_CHECK_STATUS)
            
            staticLabel.text = "\n\n*If the amount has been debited from your account then it will be refunded to your account within 72 hours\n\n"
        }
    }
    
    private func checkCardPaymentStatusService() {
        let param: [String : String] = ["mode" : "checkCardPaymentStatus"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["payment_status"] as? String {
                
                let paymentStatus = status.lowercased()
                
                if paymentStatus.isEmpty {
                    self.setPaymentStatus("failed")
                }
                else {
                    if paymentStatus == "paid" {
                        self.setPaymentStatus("paid")
                    }
                    else if paymentStatus == "failed" {
                        self.setPaymentStatus("failed")
                    }
                    else if paymentStatus == "processing" {
                        self.setPaymentStatus("processing")
                    }
                    else if paymentStatus == "no request found" {
                        
                        if StoredData.shared().isCardBlocked(cardType: .Physical) {
                            //redirect on page 3_block_card_new_card.jpeg                            
                            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                            
                            if let vc = st.instantiateViewController(withIdentifier: "CardBlockedVC") as? CardBlockedVC {
                                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                            }
                        }
                        else if StoredData.shared().isCardUnlocked(vendorType: .OLD, cardType: .Physical) {
                            self.setPaymentStatus("paid")
                        }
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension PaymentStatusVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == TAG_TRACK_CARD {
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
        else if tag == TAG_CHECK_STATUS {
            checkCardPaymentStatusService()
        }
        else if tag == TAG_TRY_AGAIN {
            if let addressID = self.addressID {
                Webservices.shared().callCardReplacePayment(addressID: addressID)
            }
            else {
                //In case user changed device and login from another device
                let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                
                if let vc = st.instantiateViewController(withIdentifier: "SelectCardAddressVC") as? SelectCardAddressVC {
                    CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                }
            }
        }
    }
}
