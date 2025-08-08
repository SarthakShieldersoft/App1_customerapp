//
//  GFSelectAmountVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 13/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class GFSelectAmountVC: UIViewController {
    
    @IBOutlet weak var transferLmtLbl: UILabel!
    @IBOutlet weak var decreaseBtn: UIButton!
    @IBOutlet weak var increaseBtn: UIButton!
    @IBOutlet weak var creditAmtLbl: UILabel!
    @IBOutlet weak var slider: MSCircularSlider!
    @IBOutlet weak var gfCardView: GFCustomCard!
    @IBOutlet weak var termsAndConditionsLbl: UILabel!
    @IBOutlet weak var chooseYourEMIBtn: NextButtonView!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var lowBalanceMsgView: UIView!
    @IBOutlet weak var lowBalanceMsgViewHeight: NSLayoutConstraint!
    @IBOutlet weak var messageLbl: UILabel!

    private var transferMode: GFModel.TransferMode!
    private var requestedAmount: Double = 0
    private var minimum_request_amount: Double = 0
    private var request_amount_increment_step: Double = 0
    private var remaining_loc: Double = 0

    private let IMPS_LIMIT = 200000.00
    
    
    override func viewDidLoad() {
        setProperties()
        
        getLocWithdrawalDetails()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setProperties(){
        topLbl.text = "Please select the amount you would like to transfer"
        topLbl.font = CustomFont.shared().GETFONT_MEDIUM(25)
        
        let text = transferMode == .Bank ? "bank account" : "Amazon wallet"
        
        let attributedTxt = NSMutableAttributedString()
        attributedTxt.append(NSAttributedString(string: "Selected amount will be credited in your \(text) Instantly!", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        gfCardView.setProperties(attributedText: attributedTxt, cardBackgroundColor: Color.CARD_GF_AMT_CRED)
        
        chooseYourEMIBtn.setProperties(nextBtnTitle: "Choose your EMI Plan", buttonBGColor: .lightGray, delegate: self, isEnabled: false)
        chooseYourEMIBtn.updateWidthConstraint(multiplier: 0.7)
        
        transferLmtLbl.textColor = Color.DARK_RED
        transferLmtLbl.font = CustomFont.shared().GETFONT_MEDIUM(17)
        
        termsAndConditionsLbl.text = "*All charges / Fees are collected by Akara Capital Advisors Pvt. Ltd."
        termsAndConditionsLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        slider.delegate = self
        slider.maximumRevolutions = 0
        slider.lineWidth = 20
        slider.handleType = .doubleCircle
        slider.unfilledColor = Color.LIGHT_GRAY
        slider.filledColor = Color.PCR_GAUGE_RED
        slider.handleColor = Color.PCR_GAUGE_RED
        slider.handle.isHighlightable = false
        slider.handle.knobColor = Color.LIGHT_GRAY
        
        setAmountLabel(amount: 0)
    }
    
    func setData(transferMode: GFModel.TransferMode){
        self.transferMode = transferMode
    }
    
    private func getLocWithdrawalDetails() {
        
        let param: [String: Any] = ["mode"          : "locWithdrawalRequestform",
                                    "transfer_to"   : transferMode.rawValue]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: GFSliderModel.self) { data in
                    
                    if let minimumAmt = data.minimum_request_amount {
                        self.minimum_request_amount = minimumAmt
                    }
                    if let steps = data.request_amount_increment_step {
                        self.request_amount_increment_step = steps
                    }
                    if let maximumAmt = data.remaining_loc {
                        self.remaining_loc = maximumAmt
                    }

                    //SA-3706
                    if let maxPercentage = data.request_max_percentage, maxPercentage > 0 {
                        let requestAmt = Double(self.remaining_loc * (maxPercentage/100))
                        
                        self.setSliderCurrentValue(amount: getRoundToNearestValue(requestAmt: requestAmt))
                    }
                    else {
                        self.setSliderCurrentValue(amount: getRoundToNearestValue(requestAmt: self.minimum_request_amount))
                    }
                                        
                    if let message = data.low_balance_message, transferMode == .Bank {
                        //"We are running low balance. so please contact our customer care support or try after sometime"
                        self.showLowBalanceMessage(msg: message)
                    }
                    else {
                        chooseYourEMIBtn.enableButton()
                    }
                }
            }
            
        }, failure: { (error, responseObj) in
            
            CommonHandler.shared().handleLOCErrors(responseObj: responseObj, bgView: self.view)
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func showLowBalanceMessage(msg: String) {
        if msg.count > 0 {
            lowBalanceMsgViewHeight.constant = 40.0
            
            messageLbl.font = CustomFont.shared().GETFONT_REGULAR(12)
            messageLbl.textColor = UIColor.black
            messageLbl.text = msg

            lowBalanceMsgView.backgroundColor = UIColor(red: 244.0 / 255.0, green: 208.0 / 255.0, blue: 63.0 / 255.0, alpha: 1.0)
        }
    }
    
    @IBAction func decreaseBtnAction(_ sender: Any) {
        let amount = self.requestedAmount - self.request_amount_increment_step
        if amount >= self.minimum_request_amount {
            setSliderCurrentValue(amount: amount)
        }
    }
    
    @IBAction func increaseBtnAction(_ sender: Any) {
        let amount = self.requestedAmount + self.request_amount_increment_step
        if amount <= self.remaining_loc {
            setSliderCurrentValue(amount: amount)
        }
    }
    
    private func setAmountLabel(amount: Double) {
        self.requestedAmount = amount

        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: "Credit amount\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(19), .foregroundColor: UIColor.black]))
        
        attributedText.append(NSAttributedString(string: "\(amount)".formatCurrency , attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(23), .foregroundColor: UIColor.black]))
        
        creditAmtLbl.attributedText = attributedText
    }
    
    private func showTransferLimit(show: Bool){
        transferLmtLbl.text = show ? "IMPS transfer limit per transaction is \("\(IMPS_LIMIT)".formatCurrency). Please transfer in multiple transactions." : ""
        chooseYourEMIBtn.isHidden = show
    }
    
    private func getAmountFromSliderValue(value: Double) -> Double {
        let amount = round((value * (self.remaining_loc - self.minimum_request_amount)) / 100) + self.minimum_request_amount
        return getRoundToNearestValue(requestAmt: amount)
    }
    
    //can not withdraw complete fund like 399892, only allowed 399500
    private func setSliderCurrentValue(amount: Double) {
        slider.currentValue = (100 * (amount - self.minimum_request_amount)) / (self.remaining_loc - self.minimum_request_amount)
    }
    
    private func getRoundToNearestValue(requestAmt: Double) -> Double {
        if self.request_amount_increment_step + self.minimum_request_amount <= self.remaining_loc {
            let newStep = floor(requestAmt / self.request_amount_increment_step)
            let amount = newStep * self.request_amount_increment_step
            
            if amount > 0, amount <= self.remaining_loc {
                return amount
            }
            else {
                return self.remaining_loc
            }
        }
        
        return self.minimum_request_amount
    }
}

extension GFSelectAmountVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let st = UIStoryboard(name: Storyboard.GET_FUNDS, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "GFTenureVC") as? GFTenureVC {
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            vc.setData(transferMode: self.transferMode, amount: Int(self.requestedAmount))
        }
    }
}

// differenceInAmt/ maxInrange * value of slider + minAmt and its roundoff
extension GFSelectAmountVC: MSCircularSliderDelegate {
    func circularSlider(_ slider: MSCircularSlider, valueChangedTo value: Double, fromUser: Bool) {
        self.setAmountLabel(amount: getAmountFromSliderValue(value: value))

        if transferMode == .Bank {
            showTransferLimit(show: self.requestedAmount > IMPS_LIMIT)
        }
    }
}
