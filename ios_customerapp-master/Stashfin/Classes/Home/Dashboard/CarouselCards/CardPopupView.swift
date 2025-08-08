//
//  CardPopupView.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


@objc protocol CardPopupDelegate {
    func cardNextButtonAction(tag: Int)
    @objc optional func linkButtonAction(tag: Int)
    @objc optional func closeButtonAction(tag: Int)
}

class CardPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var descTextView: NonSelectableLinkTextView!
    @IBOutlet weak var linkButton: UIButton!
    @IBOutlet weak var linkButtonHeight: NSLayoutConstraint!

    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var buttonViewHeight: NSLayoutConstraint!
    @IBOutlet weak var headerImageView: UIImageView!
    @IBOutlet weak var closeButtonHeight: NSLayoutConstraint!
    @IBOutlet var imageViewHeight: NSLayoutConstraint!

    @IBOutlet var bgButton: UIButton!
    
    private var delegate: CardPopupDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(title: String, message: String, delegate: CardPopupDelegate? = nil, showCloseButton: Bool = false, showHeaderImage: Bool = false, headerImage: String = "", showNextButton: Bool = true, nextButtonTitle: String = "", enableNextButton: Bool = true, showLinkButton: Bool = false, linkButtonTitle: String = "", enableDismissOnTouch: Bool = false, tag: Int = 100) {
        
        imageViewHeight.constant = showHeaderImage ? 80 : 0
        closeButtonHeight.constant = showCloseButton ? 30 : 0
        buttonViewHeight.constant = showNextButton ? 45 : 0
        linkButtonHeight.constant = showLinkButton ? 30 : 0

        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        descTextView.font = CustomFont.shared().GETFONT_REGULAR(16)

        self.tag = tag
        self.delegate = delegate
        bgButton.isEnabled = enableDismissOnTouch
        
        buttonView.setProperties(nextBtnTitle: nextButtonTitle.isEmpty ? "OK" : nextButtonTitle, delegate: self, isEnabled: enableNextButton)

        staticLabel1.text = title
        setupTextViewText(htmlStr: message)

        linkButton.setTitle(linkButtonTitle, for: .normal)
        linkButton.setUnderline()
        
        if !headerImage.isEmpty {
            headerImageView.image = UIImage(named: headerImage)
        }
    }
    
    private func setupTextViewText(htmlStr: String) {
        
        let font = descTextView.font ??  CustomFont.shared().GETFONT_REGULAR(16)

        let htmlStr = String(format:"<span style=\"font-family: \(font.familyName); font-size: \(font.pointSize)\">%@</span>", htmlStr)
        descTextView.isScrollEnabled = false
        descTextView.setProperties(attributedText: htmlStr.htmlAttributedString())
    }

    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
            self.setupTextViewScroll()
        })
    }
    
    private func setupTextViewScroll() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.descTextView.isScrollEnabled = (self.bounds.size.height - 140 > self.popupView.bounds.height)
        }
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
        delegate?.closeButtonAction?(tag: self.tag)
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    @IBAction func linkButtonClicked(_ sender: Any) {
        self.alpha = 0
        delegate?.linkButtonAction?(tag: self.tag)
    }
}

extension CardPopupView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
        delegate?.cardNextButtonAction(tag: self.tag)
    }
}
