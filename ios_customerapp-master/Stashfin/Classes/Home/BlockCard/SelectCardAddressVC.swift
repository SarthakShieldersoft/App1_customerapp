//
//  SelectCardAddressVC.swift
//  Stashfin
//
//  Created by Mac New on 18/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class SelectCardAddressVC: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var homeAddRadioView: RadioButtonView!
    @IBOutlet weak var officeAddRadioView: RadioButtonView!
    @IBOutlet weak var tcLabel: UILabel!
    
    @IBOutlet weak var addressView: UIView!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var landmarkLabel: UILabel!
    @IBOutlet weak var cityLabel: UILabel!
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var pincodeLabel: UILabel!
    
    private var addressDic: [String : Any]?
    private var textPopupView: CustomPopupView!
    private var addressID = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getAddressDetailsService()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.BLOCK_CARD_ADDRESS_SELECTION.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Select Address")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        containerView.setCornerRadius()
        containerView.setShadow()
        setTitle(charge: "250")
        
        addressView.setCornerRadius()
        addressView.setShadow()
        
        homeAddRadioView.setProperties(title: "Home Address", delegate: self)
        officeAddRadioView.setProperties(title: "Office Address", delegate: self)
        
        buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
        
        tcLabel.font = CustomFont.shared().GETFONT_ITALIC(14)
        tcLabel.text = "\n\n*To change your current address please visit Contact-Us page of the Stashfin Website/App.\n"
    }
    
    private func getText(title: String, substring: String) -> NSAttributedString {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: title, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(substring)", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        return fullAttributedString
    }
    
    private func setTitle(charge: String) {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "You will be charged \(charge.formatCurrency) for a new Stashfin Credit Line Card", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nWhere do you want your card to be delivered?", attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        titleLabel.attributedText = fullAttributedString
    }
    
    private func setAddress(key: String, title: String) {
        if let dic = self.addressDic, let addressData = dic[key] as? [String : Any] {
            var address = ""
            
            if let flat = addressData["house_flat_no"] as? String, !flat.isEmpty, let address1 = addressData["address_line_1"] as? String, let address2 = addressData["address_line_2"] as? String {
                
                address = flat + " " + address1 + " " + address2
            }
            else {
                address = CommonUtils.shared().getValidatedString(string: addressData["address"])
            }
            
            self.addressLabel.attributedText = self.getText(title: title, substring: address)
            
            self.landmarkLabel.attributedText = self.getText(title: "Landmark", substring: CommonUtils.shared().getValidatedString(string: addressData["landmark"]))
            
            self.cityLabel.attributedText = self.getText(title: "City", substring: CommonUtils.shared().getValidatedString(string: addressData["city_name"]))
            
            self.stateLabel.attributedText = self.getText(title: "State", substring: CommonUtils.shared().getValidatedString(string: addressData["state_name"]))
            
            self.pincodeLabel.attributedText = self.getText(title: "Pin Code", substring: CommonUtils.shared().getValidatedString(string: addressData["pin"]))
            
            self.addressID = CommonUtils.shared().getValidatedString(string: addressData["address_id"])
        }
    }
    
    /*
     {"current_address":{"ownership_type":"Rented with Friends","occupied_since":"2020","house_flat_no":"K-77","address_line_1":"kotla mubarkpur","address_line_2":"defenece colony","address":"K-77 kotla mubarkpur defenece colony","state_name":"Delhi NCR","city_name":"Delhi","pin":"110003","is_address_verify":null,"landmark":"near bus stop","address_id":1},"office_address":{"house_flat_no":"K-727","address_line_1":"suraj palace ","address_line_2":"barola sector 49","address":"K-727 suraj palace  barola sector 49","state_name":"Delhi NCR","city_name":"Noida","pin":"201301","is_address_verify":null,"landmark":"near bus stop","address_id":3}}
     */
    
    private func getAddressDetailsService() {
        let param: [String : String] = ["mode" : "dash_verify_address"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                self.addressDic = dictionary
                self.selectedRadioButton(view: self.homeAddRadioView)
                
                if let dic = self.addressDic, let charge = dic["charge"] as? String {
                    self.setTitle(charge: charge)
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

extension SelectCardAddressVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if self.textPopupView == nil
        {
            let msg = "<html><body>Your request has been noted successfully. Please make the payment for your new Stashfin Credit Line Card</br></body></html>"
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "", message: msg, bottomText: "\n*There are no additional charges for payments made using Debit Cards. You might be charged a nominal fee for payments made using NetBanking, Wallets and UPI.\n", delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "thankyou_round", showNextButton: true, nextButtonTitle: "Make Payment")
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
}

extension SelectCardAddressVC: RadioButtonDelegate {
    
    func selectedRadioButton(view: RadioButtonView) {
        
        if !view.radioButton.isSelected {
            view.radioButton.isSelected = true
            
            if view == homeAddRadioView {
                officeAddRadioView.setButtonState(isSelected: false)
                
                setAddress(key: "current_address", title: "Home Address")
            }
            else {
                homeAddRadioView.setButtonState(isSelected: false)
                
                setAddress(key: "office_address", title: "Office Address")
            }
        }
    }
}

extension SelectCardAddressVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        Webservices.shared().callCardReplacePayment(addressID: self.addressID)
    }
}


