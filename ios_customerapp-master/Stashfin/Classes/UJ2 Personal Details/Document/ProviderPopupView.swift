//
//  ProviderPopupView.swift
//  Stashfin
//
//  Created by Mac New on 29/10/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol ProviderPopupDelgate {
    func providerCallBack(selectedProvider: DropDown?, number: String, fromCamera: Bool, cellIndex: Int)
}


class ProviderPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var enterNumberView: CustomTextFieldView!
    @IBOutlet weak var dropdownTypeLOV: LOVFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var staticLabel: UILabel!
    
    private var delegate: ProviderPopupDelgate?
    private var selectedProvider: DropDown?
    private var tfPlaceholder = ""
    private var fromCamera: Bool!
    private var cellIndex: Int!
    
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: ProviderPopupDelgate, list: [DropDown]? = nil, title: String, tfPlaceholder: String, fromCamera: Bool, cellIndex: Int) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.delegate = delegate
        self.fromCamera = fromCamera
        self.cellIndex = cellIndex
        
        if let list = list {
            dropdownTypeLOV.isHidden = false
            
            dropdownTypeLOV.setLOVProperties(lovListTitle: "Provider", tag: 101, autoFillValue: "", delegate: self, optionArray: list)
        }
        else {
            dropdownTypeLOV.isHidden = true
        }
        
        self.tfPlaceholder = tfPlaceholder
        enterNumberView.setProperties(placeHolder: tfPlaceholder, delegate: self)
        
        staticLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        staticLabel.text = title
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
    }
    
    func showPopup() {
        enterNumberView.setFieldValue()
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        enterNumberView.hideKeyboard()
        self.removeFromSuperview()
        self.alpha = 0
    }
    
    func getSelectedProvider() -> DropDown? {
        return self.selectedProvider
    }
}

extension ProviderPopupView: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        return text.isAlphanumeric
    }
}

extension ProviderPopupView: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        self.selectedProvider = selectedObj
    }
}

extension ProviderPopupView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if !dropdownTypeLOV.isHidden, getSelectedProvider() == nil {
            CommonAlert.shared().showAlert(message: "Please select provider")
            return
        }
        
        if enterNumberView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: "Please \(self.tfPlaceholder)")
            return
        }
        
        closeButtonAction(UIButton())
        
        delegate?.providerCallBack(selectedProvider: getSelectedProvider(), number: enterNumberView.getFieldValue(), fromCamera: self.fromCamera, cellIndex: self.cellIndex)
    }
}
