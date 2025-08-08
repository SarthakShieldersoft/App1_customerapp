//
//  YourFeedbackPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

protocol YourFeedBackPopUpDelegate {
    func didTapOnCrossBUtton(tag:Int)
}

class YourFeedBackPopUp: UIView {
    
    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var feedBackButtonLbl : UILabel!
    @IBOutlet weak var submitButton : NextButtonView!
    @IBOutlet weak var feedbackTextView : UITextView!
    
    let vModel = YourFeedBackVM()
    var delegate : YourFeedBackPopUpDelegate?
    
    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.round(corners: [.topLeft,.topRight] , cornerRadius: 30)
    }
    
    private func configureView() {
        feedBackButtonLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        feedbackTextView.setTextFieldViewProperties(autoCapitalize: false)
        feedbackTextView.placeholder = vModel.model.placeHolderTitle
        feedbackTextView.font = CustomFont.shared().GETFONT_REGULAR(16)
        feedBackButtonLbl.text = vModel.model.feedbackText
        submitButton.setProperties(nextBtnTitle: vModel.model.doneTitle, delegate: self, isEnabled: true)
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat, delegate : YourFeedBackPopUpDelegate?){
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.delegate = delegate
        self.configureView()
    }
    
    func showPopup() {
        self.alpha = 1
        popUpView.alpha = 0
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction private func crossBUttonAction(sender:UIButton) {
        delegate?.didTapOnCrossBUtton(tag: sender.tag)
    }
    
    @IBAction private func bgButtonClicked(sender:UIButton) {
        delegate?.didTapOnCrossBUtton(tag: sender.tag)
    }
}

extension YourFeedBackPopUp : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if feedbackTextView.text.count < Constants.LANDMARK_MIN_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_MESSAGE)
            return
        }
        feedbackTextView.resignFirstResponder()

        vModel.setMessage(message: feedbackTextView.text)
        vModel.callSaveFeedbackService { [weak self] isSuccess in
            self?.delegate?.didTapOnCrossBUtton(tag: 1)
        }
    }
}
