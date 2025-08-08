//
//  FTConfirmPopup.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit



class ReadableView: UIView {
    @IBOutlet weak var staticLabel: UILabel!

    func setProperties(line1: String, line2: String) {
        let fullAttributedString = NSMutableAttributedString()
        fullAttributedString.append(NSAttributedString(string: line1,
                                                       attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17),
                                                                    .foregroundColor: UIColor.black]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(line2)",
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17),
                                                                   .foregroundColor: UIColor.black]))

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 8
        paragraphStyle.alignment = .left
        fullAttributedString.addAttribute(.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, fullAttributedString.length))

        staticLabel.attributedText = fullAttributedString
    }
}

class FTConfirmPopup: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var read1View: ReadableView!
    @IBOutlet weak var read2View: ReadableView!
    @IBOutlet weak var read3View: ReadableView!
    @IBOutlet weak var read4View: ReadableView!
    @IBOutlet weak var buttonView: NextButtonView!
    
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties() {
                
        read1View.setProperties(line1: "Transfer To", line2: "Jessica Kumar")
        read2View.setProperties(line1: "Amount", line2: "3546".formatCurrency)
        read3View.setProperties(line1: "Remark (Optional)", line2: "Jessica Kumar")
        read4View.setProperties(line1: "Date", line2: "16-Oct-2019")

        buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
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
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}

extension FTConfirmPopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0

        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)

        if let vc = st.instantiateViewController(withIdentifier: "FTOTPVC") as? FTOTPVC {
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}
