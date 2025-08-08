//
//  DateSelectionPopUpVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
protocol DateSelectionPopUpDelegate {
    func didTapOnBgButton(tag : Int)
    func isValidDuration(isValid : Bool)
}
class DateSelectionPopUp: UIView {
    
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var dateSelectionView1 : CustomTextFieldView!
    @IBOutlet weak var dateSelectionView2 : CustomTextFieldView!
    @IBOutlet weak var nextButtonView : NextButtonView!
    @IBOutlet weak var containerView : UIView!
    @IBOutlet weak var toastLbl : UILabel!
    var delegate : DateSelectionPopUpDelegate?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        containerView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
    }
    
    func doInitialConfigurations(delegate : DateSelectionPopUpDelegate?,width: CGFloat, height: CGFloat){
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.delegate = delegate
        setData()
    }
    
    private func setData() {
        toastLbl.textColor = Color.DARK_RED
        toastLbl.text = ""
        titleLbl.text = "Select Duration"
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLbl.textColor = UIColor.black
        dateSelectionView1.setProperties(placeHolder: "Select From date", type: .DATE, delegate: self, enabled: true, showLeftIcon: false, showRightIcon: true, leftIcon: "reference_phone")
        dateSelectionView2.setProperties(placeHolder: "Select To date", type: .DATE, delegate: self, enabled: true, showLeftIcon: false, showRightIcon: true, leftIcon: "reference_phone")
        nextButtonView.setProperties(nextBtnTitle: "Confirm", delegate: self,isEnabled: true)
        dateSelectionView1.setFieldTitle(title: "From")
        dateSelectionView2.setFieldTitle(title: "To")
    }
    
    func showPopup() {
        
        self.alpha = 1
        containerView.alpha = 0
        self.containerView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.containerView.alpha = 1.0
            self.containerView.frame.origin.y -= 100
        })
        
    }
    
    @IBAction private func bgButtonAction(sender : UIButton){
        delegate?.didTapOnBgButton(tag: sender.tag)
    }
}

extension DateSelectionPopUp : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let fromDate = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionView1.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        let toDate = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dateSelectionView2.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        let isAscending = fromDate.compare(toDate) == ComparisonResult.orderedAscending
        if isAscending {
            delegate?.isValidDuration(isValid: true)
            toastLbl.text = ""
        }else{
            toastLbl.text = "Please select valid duration"
        }
    }
}

extension DateSelectionPopUp : CustomTFViewDelegate {
    func validateFields() {
        
    }
    
}
