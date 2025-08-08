//
//  GFPCRGetReportPopup.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

protocol GFPCRGetReportPopupDelegate {
    func getReportButtonAction(tag: Int)
}

class GFPCRGetReportPopup: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var checkMarkView1 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView2 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView3: CheckMarkCustomView!
    
    private var delegate: GFPCRGetReportPopupDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    private func getText1() -> NSAttributedString {
        return NSMutableAttributedString().makeAttributedString(stringFirst: "Credit Score and Summary\n", attributesDict1: [.font : CustomFont.shared().GETFONT_MEDIUM(16), .foregroundColor: Color.DARK_BLUE], stringSecond: "An overview of your credit health,\ncreditworthiness and credit utilization.", attributesDict2: [.font:CustomFont.shared().GETFONT_REGULAR(13), .foregroundColor:UIColor.black])
    }
    
    private func getText2() -> NSAttributedString {
        return NSMutableAttributedString().makeAttributedString(stringFirst: "Account Information\n", attributesDict1: [.font : CustomFont.shared().GETFONT_MEDIUM(16), .foregroundColor: Color.DARK_BLUE], stringSecond: "Displays previous lenders and loan related\ndetails with them.", attributesDict2: [.font:CustomFont.shared().GETFONT_REGULAR(13), .foregroundColor:UIColor.black])
    }
    
    private func getText3() -> NSAttributedString {
        return NSMutableAttributedString().makeAttributedString(stringFirst: "Enquiry Information\n", attributesDict1: [.font : CustomFont.shared().GETFONT_MEDIUM(16), .foregroundColor: Color.DARK_BLUE], stringSecond: "Provides details of all the enquiries made\nby the lenders.", attributesDict2: [.font:CustomFont.shared().GETFONT_REGULAR(13), .foregroundColor:UIColor.black])
    }
    
    func setProperties(delegate: GFPCRGetReportPopupDelegate? = nil) {
        
        self.tag = 100
        self.delegate = delegate
        
        staticLabel1.font = CustomFont.shared().GETFONT_MEDIUM(18)
        
        
        staticLabel1.attributedText = NSMutableAttributedString().attributedText("What's in your Credit Report?", color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_BOLD(23))
        
        checkMarkView1.setPropertiesWithAttributedText(imageName: "pcr_i1", attributedTitle: getText1())
        checkMarkView2.setPropertiesWithAttributedText(imageName: "pcr_i2", attributedTitle: getText2())
        checkMarkView3.setPropertiesWithAttributedText(imageName: "pcr_i3", attributedTitle: getText3())
        
        buttonView.setProperties(nextBtnTitle: "Get Report", delegate: self)
    }
    
    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func bgBtnAction(_ sender: Any) {
        self.alpha = 0
    }
}

extension GFPCRGetReportPopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
        delegate?.getReportButtonAction(tag: self.tag)
    }
}
