//
//  RaiseConcernPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 20/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

protocol RaiseConcernPopUpDelegate {
    func didTapOnCrossButton(tag:Int)
}

class RaiseConcernPopUp : UIView {
    
    
    @IBOutlet weak var popUpView : UIView!
    @IBOutlet weak var containerView : UIView!
    @IBOutlet weak var popUpViewHeight: NSLayoutConstraint!
    @IBOutlet weak var imgView : UIImageView!
    @IBOutlet weak var titelLbl : UILabel!
    @IBOutlet weak var chatButton : NextButtonView!
    
    @IBOutlet weak var callBackButtonConstant: NSLayoutConstraint!
    @IBOutlet weak var chatButtonConstant: NSLayoutConstraint!
    @IBOutlet weak var requestCallBackButton : NextButtonView!
    @IBOutlet weak var requestCallBacklbl : UILabel!
    @IBOutlet weak var createTicketButton : NextButtonView!
    private var delegate : RaiseConcernPopUpDelegate?
    private var yourFeedBackPopUp: YourFeedBackPopUp!

    let vModel = RaiseConcernPopUpVM()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("RaiseConcernPopUp", owner: self, options: nil)
        containerView.fixInView(self)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        popUpView.setCornerRadius(radius: 30)
    }
    
    private func configureView() {
        requestCallBacklbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        titelLbl.attributedText = vModel.getAttributedTitle()
        requestCallBacklbl.text = vModel.model.callTitle
        chatButton.setProperties(nextBtnTitle: vModel.model.chatWithUsTitle, delegate: self, tag: vModel.chatButtonTag , isEnabled: true)
        chatButton.setLeftImageAndRightLabel(imgName: "chat_us")
        requestCallBackButton.setProperties(nextBtnTitle: vModel.model.callButtonTitle, delegate: self, tag: vModel.requestButtonTag, isEnabled: true)
        requestCallBackButton.setLeftImageAndRightLabel(imgName: "call_me")
        createTicketButton.setProperties(nextBtnTitle: vModel.model.ticketButtonText, delegate: self, tag: vModel.createTicketButtonTag, isEnabled: true)
        createTicketButton.setLeftImageAndRightLabel(imgName: "create_ticket")
        if vModel.showChatWithUsButton(){
            chatButtonConstant.constant = 0
        } else {
            chatButtonConstant.constant = 45
        }
        guard let isCallMe = vModel.getCallMeStatus() else {
            callBackButtonConstant.constant = 0
            return
        }
        if isCallMe == 1 {
            callBackButtonConstant.constant = 45
        }else{
            callBackButtonConstant.constant = 0
        }
    }
    
    func doInitialConfigurations(width: CGFloat, height: CGFloat , delegate : RaiseConcernPopUpDelegate , isCallMe :Int?){
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.delegate = delegate
        vModel.setCallMeStatus(isCallme: isCallMe)
        self.configureView()
    }
    
    func showPopup(){
        self.alpha = 1
        popUpView.alpha = 0
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    
    @IBAction private func crossBUttonAction(sender:UIButton) {
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
    
    @IBAction private func bgButtonClicked(sender:UIButton) {
        delegate?.didTapOnCrossButton(tag: sender.tag)
    }
}

extension RaiseConcernPopUp : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        switch tag {
        case vModel.chatButtonTag:
            let vc = WebPageVC()
            vc.setData(url: vModel.chatlink, urlType: .WEB_LINK)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            delegate?.didTapOnCrossButton(tag: tag)
        case vModel.requestButtonTag:
            delegate?.didTapOnCrossButton(tag: tag)
            vModel.serviceCallMe { isSuccess in
                
            }
            return
        case vModel.createTicketButtonTag:
            delegate?.didTapOnCrossButton(tag: tag)
            self.yourFeedBackPopUp = .fromNib()
            self.yourFeedBackPopUp.doInitialConfigurations(width: self.frame.size.width, height: self.frame.size.height, delegate: self)
            CommonHandler.shared().homeNavController.view.addSubview(yourFeedBackPopUp)
            self.yourFeedBackPopUp.showPopup()
            return
        default:
            return
        }
        
    }
}

extension RaiseConcernPopUp :YourFeedBackPopUpDelegate{
    func didTapOnCrossBUtton(tag: Int) {
        yourFeedBackPopUp.removeFromSuperview()
    }
}
