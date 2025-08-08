//
//  CustomPopupView.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


@objc protocol CustomPopupDelegate {
    @objc optional func actionCallBack(tag: Int)
    @objc optional func actionCallBack(fromCamera: Bool, cellIndex: Int)
    @objc optional func closeButtonAction(tag: Int)
}

class CustomPopupView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel1TopMargin: NSLayoutConstraint!
    @IBOutlet weak var staticLabel1BottomMargin: NSLayoutConstraint!
    @IBOutlet weak var descTextView: NonSelectableLinkTextView!
    @IBOutlet weak var staticLabel2: UILabel!

    @IBOutlet weak var nextButtonView: NextButtonView!
    @IBOutlet weak var cancelButtonView: NextButtonView!
    @IBOutlet weak var stackViewBottomMargin: NSLayoutConstraint!
    @IBOutlet weak var headerImageView: UIImageView!
    @IBOutlet weak var closeButtonHeight: NSLayoutConstraint!
    @IBOutlet var imageViewHeight: NSLayoutConstraint!

    @IBOutlet var bgButton: UIButton!
    
    private var delegate: CustomPopupDelegate?
    private var fromCamera: Bool!
    private var cellIndex: Int!

    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        staticLabel1.font = CustomFont.shared().GETFONT_BOLD(20)
        descTextView.font = CustomFont.shared().GETFONT_REGULAR(16)
        staticLabel2.font = CustomFont.shared().GETFONT_REGULAR(14)
        popupView.setCornerRadius(radius: 15)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.popupView.alpha = 0
    }
    
    func setProperties(fromCamera: Bool, cellIndex: Int) {
        self.fromCamera = fromCamera
        self.cellIndex = cellIndex
    }
    
    func setProperties(title: String, message: String, bottomText: String = "", delegate: CustomPopupDelegate? = nil, showCloseButton: Bool = false, showHeaderImage: Bool = false, headerImage: String = "", showNextButton: Bool = true, nextButtonTitle: String = "", enableNextButton: Bool = true, showCancelButton: Bool = false, cancelButtonTitle: String = "", enableDismissOnTouch: Bool = true, tag: Int = 100) {
        //SK Change - buttonView round issue comes when popup is already created and nextButton show/hide in two popups
        imageViewHeight.constant = showHeaderImage ? 100 : 0
        closeButtonHeight.constant = showCloseButton ? 30 : 0
        stackViewBottomMargin.constant = (showNextButton || showCancelButton || !bottomText.isEmpty) ? 10 : 0

        nextButtonView.isHidden = !showNextButton
        cancelButtonView.isHidden = !showCancelButton

        self.tag = tag
        self.delegate = delegate
        bgButton.isEnabled = enableDismissOnTouch
        
        nextButtonView.setProperties(nextBtnTitle: nextButtonTitle.isEmpty ? "OK" : nextButtonTitle, delegate: self, tag: self.tag, isEnabled: enableNextButton)
        cancelButtonView.setProperties(nextBtnTitle: cancelButtonTitle.isEmpty ? "Cancel" : cancelButtonTitle, delegate: self, tag: self.tag+1)
        cancelButtonView.nextButton.setBackButtonProperties()

        staticLabel1.text = title
        setupTextViewText(htmlStr: message)
        staticLabel2.text = bottomText

        if !headerImage.isEmpty {
            headerImageView.image = UIImage(named: headerImage)
        }
        
        if headerImage.isEmpty, title.isEmpty {
            self.staticLabel1TopMargin.constant = 0
            self.staticLabel1BottomMargin.constant = 0
        }
        else {
            self.staticLabel1TopMargin.constant = 20
            self.staticLabel1BottomMargin.constant = 20
        }
    }
    
    private func setupTextViewText(htmlStr: String) {
        
        let font = descTextView.font ??  CustomFont.shared().GETFONT_REGULAR(16)
        let htmlStr = String(format:"<span style=\"font-family: \(font.familyName); font-size: \(font.pointSize)\">%@</span>", htmlStr)
        descTextView.isScrollEnabled = false
        descTextView.setProperties(attributedText: htmlStr.htmlAttributedString())
    }
    
    func setRoundCornersForHeaderImage(){
        headerImageView.setCornerRadius(radius: 50)
    }
    
    func setAlignmentForMessageText(alignment :NSTextAlignment ){
        descTextView.textAlignment = alignment
    }

    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        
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
}

extension CustomPopupView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
        delegate?.actionCallBack?(tag: tag)
        delegate?.actionCallBack?(fromCamera: fromCamera, cellIndex: cellIndex)
    }
}
