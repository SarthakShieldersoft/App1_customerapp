//
//  DocNamePopupView.swift
//  Stashfin
//
//  Created by Mac on 19/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol DocNamePopupDelegate {
    func getDocName(title: String)
}

class DocNamePopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var bgButton: UIButton!
    @IBOutlet weak var docNameView: CustomTextFieldView!
    @IBOutlet weak var okButton: UIButton!
    @IBOutlet weak var cancelButton: UIButton!
    
    private var delegate: DocNamePopupDelegate?
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: DocNamePopupDelegate) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        docNameView.setProperties(placeHolder: "Document Name", delegate: self)

        self.delegate = delegate
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        
        okButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        cancelButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        okButton.setTitle("OK", for: .normal)
        cancelButton.setTitle("CANCEL", for: .normal)
    }
    
    func showPopup() {
        docNameView.setFieldValue()
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        docNameView.hideKeyboard()
        self.alpha = 0
    }
    
    @IBAction func okButtonAction(_ sender: Any) {
        if docNameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: "Please enter document name.")
            return
        }
        bgButton.sendActions(for: .touchUpInside)
        delegate?.getDocName(title: docNameView.getFieldValue())
    }
}

extension DocNamePopupView: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        return text.isAlphanumericAndSpace
    }
}
