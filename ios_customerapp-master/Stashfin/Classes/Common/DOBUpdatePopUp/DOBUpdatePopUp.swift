//
//  DOBUpdatePopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 26/06/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

enum DOBUpdateType {
    case BasicDetails
    case AddressDetails
}

protocol DOBUpdatePopUpDelegate {
    func onPressedConfirm(dob: String)
}

class DOBUpdatePopUp: UIView {
    
    @IBOutlet weak var nonSelectableLinkTextView: NonSelectableLinkTextView!
    @IBOutlet weak var dobView: CustomTextFieldView!
    @IBOutlet weak var confirmButtonView: NextButtonView!
    @IBOutlet weak var cancelButtonView: NextButtonView!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var bgBtn: UIButton!
    @IBOutlet weak var popupView: UIView!
    
    private let CANCEL_TAG      = 1000
    private let CONFIRM_TAG     = 1001
    
    private var delegate: DOBUpdatePopUpDelegate?
    
    private var date: String = ""
    private var attempt: Int = 1    //for address
    private var typeOfDOBUpdate: DOBUpdateType!
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.popupView.setCornerRadius(radius: 15)
    }
    
    func setProperties(date: String, delegate: DOBUpdatePopUpDelegate? = nil, typeOfDOBUpdate: DOBUpdateType = DOBUpdateType.BasicDetails) {
        self.typeOfDOBUpdate = typeOfDOBUpdate
        self.delegate = delegate
        self.date = date
        
        topLbl.text = "Confirm Date of Birth"
        topLbl.font = CustomFont.shared().GETFONT_BOLD(22)
        
        setDescriptionView()
        nonSelectableLinkTextView.isHidden = false              //when setting properties again
        
        dobView.isHidden = true
        
        cancelButtonView.setProperties(nextBtnTitle: "Cancel", nextBtnTitleColor: .darkGray, buttonBGColor: Color.LIGHTER_GRAY, delegate: self, tag: CANCEL_TAG)
        cancelButtonView.updateWidthConstraint(multiplier: 0.8)
        
        confirmButtonView.setProperties(nextBtnTitle: "Confirm", delegate: self, tag: CONFIRM_TAG)
        confirmButtonView.updateWidthConstraint(multiplier: 0.8)
    }
    
    private func PressedEdit() {    //When pressed edit setting the dobView properties and hinding the other view
        topLbl.text = "Select Date of Birth"
        dobView.setProperties(placeHolder: "Date of Birth", type: .DOB,removeTopMargin: true, showLeftIcon: true, showRightIcon: true, leftIcon: "dob_2")
        dobView.setFieldValue(text: date)
        dobView.isHidden = !dobView.isHidden
        nonSelectableLinkTextView.isHidden = !nonSelectableLinkTextView.isHidden
    }
    
    private func setDescriptionView() {
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "Please confirm that your Date of Birth is correct as ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        attributedText.append(NSAttributedString(string: "\(date) ", attributes: [.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        attributedText.append(NSAttributedString(string: "or ", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        attributedText.append(NSAttributedString(string: "Edit",
                                                           attributes:[.link: URL(string: "Edit")!,
                                                                       .font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        nonSelectableLinkTextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED]
        nonSelectableLinkTextView.delegate = self
        nonSelectableLinkTextView.setProperties(attributedText: attributedText)
    }
    
    private func dobUpdate() {
        var param = ["mode" :       "update_dob",
                     "dob"  :      CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: !dobView.isHidden ? dobView.getFieldValue() : date, outputFormat: Constants.DATE_FORMAT_SERVICE)]
     
        if typeOfDOBUpdate == DOBUpdateType.AddressDetails {                        //for address
            param["attempt"] = "\(attempt)"
        }
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL,paramaters: param, success: {
            (header, responseObj) in
            
        }, failure: {
            (error, responseObj) in
            if let error = error {
                if error == "DOB Not Updated" && self.typeOfDOBUpdate == DOBUpdateType.AddressDetails { //for address
                    self.attempt += 1
                    self.delegate?.onPressedConfirm(dob: !self.dobView.isHidden ? self.dobView.getFieldValue() : self.date)
                }
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func onPressBgBtn(_ sender: Any) {
        self.removeFromSuperview()
    }
}

extension DOBUpdatePopUp: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if tag == CANCEL_TAG {
            self.removeFromSuperview()
        }
        else if tag == CONFIRM_TAG {        //When confirm btn is pressed it can have 2 actions. i.e if its DOBView or nonSelectable link
            if typeOfDOBUpdate != DOBUpdateType.AddressDetails {
                delegate?.onPressedConfirm(dob: !dobView.isHidden ? dobView.getFieldValue(): date)
            }
            dobUpdate()
            self.removeFromSuperview()
        }
    }
}

extension DOBUpdatePopUp: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if URL.absoluteString == "Edit" {
                PressedEdit()
            }
        }
        return false
    }
}
