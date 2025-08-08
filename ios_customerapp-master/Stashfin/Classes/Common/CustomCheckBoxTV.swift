//
//  CustomCheckBoxTV.swift
//  Discussion
//
//  Created by ST-MacBookpro on 09/09/23.
//

import Foundation
import UIKit

protocol CustomCheckBoxTVDelegate {
    func textView(shouldInteractWith URL: URL)
}

class CustomCheckBoxTV: UIView {
    
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var checkBox: UIButton!
    @IBOutlet weak var textView: NonSelectableLinkTextView!
    
    private var delegate: CustomCheckBoxTVDelegate?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomCheckBoxTV", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(attributedText: NSAttributedString, delegate: CustomCheckBoxTVDelegate? = nil, linkColor: UIColor = Color.LIGHT_BLUE) {
        self.delegate = delegate
        self.backgroundColor = .clear
        customContainerVw.backgroundColor = .clear
        
        checkBox.setCheckboxProperties()
        
        textView.setProperties(attributedText: attributedText)
        textView.linkTextAttributes = [.foregroundColor: linkColor]
        textView.backgroundColor = .clear
        textView.delegate = self
        textView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        textView.isScrollEnabled = false
        
        // adjust UITextView Height
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.sizeToFit()
    }
    
    func isCheckBoxSelected() -> Bool {
        return checkBox.isSelected
    }
    
    @IBAction func checkBoxBtnAction(_ sender: Any) {
        checkBox.isSelected = !checkBox.isSelected
    }
}

extension CustomCheckBoxTV: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        delegate?.textView(shouldInteractWith: URL)
        return false
    }
}
