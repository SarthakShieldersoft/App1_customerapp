//
//  CardDashBoardVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 29/11/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol CardDashBoardVCDelegate : AnyObject {
    func callBack()
}

class CardDashBoardVC: UIViewController {
    
    @IBOutlet weak var checkMarkView1 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView2 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView3 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView4 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView5 : CheckMarkCustomView!
    
    @IBOutlet weak var bannerLbl : UILabel!
    @IBOutlet weak var containerView : UIView!
    @IBOutlet weak var underLineButton : UIButton!
    @IBOutlet weak var stashFinCardView : UIView!
    @IBOutlet weak var bankAccountView : UIView!
    @IBOutlet weak var stashLbl : UILabel!
    @IBOutlet weak var bankLbl : UILabel!
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var cardSelectionImageView : UIImageView!
    @IBOutlet weak var bankSelectionImageView : UIImageView!
    @IBOutlet weak var nxtButton : UIButton!
    @IBOutlet weak var getCardButton : UIButton!
    @IBOutlet weak var bannerImageView : UIImageView!
    @IBOutlet weak var getCardButtonTop : NSLayoutConstraint!
    @IBOutlet weak var getCardButtonBottom : NSLayoutConstraint!

    
    weak var delegate : CardDashBoardVCDelegate?
    var isCard  = true
    var isBank  = true
    let vModel = CardDashBoardVM()
    var cashBackAmount : String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        containerView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
        containerView.setShadow(radius: 30)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_SLIDER_PAGE.rawValue
        CommonHandler.shared().showFloatingButton()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()
    }
    
    private func doInitialConfigurations() {
        
        let regularFont = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        underLineButton.setTitle(vModel.getUnderLineText(), for: .normal)
        underLineButton.setUnderline(color: UIColor.darkGray)
        stashFinCardView.addViewBorder(borderColor: UIColor(red: 0/255, green: 100/255, blue: 0/255, alpha: 1).cgColor , borderWith: 1.0, borderCornerRadius: 20)
        bankAccountView.addViewBorder(borderColor: UIColor.gray.cgColor, borderWith: 1.0, borderCornerRadius: 20)
        
        stashLbl.font = regularFont
        stashLbl.text = vModel.getStashText()
        stashLbl.textColor = UIColor.darkGray
        
        bankLbl.font = regularFont
        bankLbl.text = vModel.getBankText()
        bankLbl.textColor = UIColor.darkGray
        
        if let free_loc_eligible = StoredData.shared().loginDataModel?.free_loc_eligible, free_loc_eligible == true {
            bannerLbl.font = CustomFont.shared().GETFONT_REGULAR(12)
            bannerLbl.textColor = UIColor.white
            bannerLbl.text = vModel.getBannerText()
            bannerImageView.isHidden = false
        }
        else {
            bannerImageView.isHidden = true
            bannerLbl.isHidden = true
        }
        
        if let free_loc_eligible = StoredData.shared().loginDataModel?.free_loc_eligible, free_loc_eligible == true  {
            setDataForFreeLocCard()
        }
        else {
            setDataForNonFreeLocCard()
            checkMarkView1.isHidden = true
        }
        
        if let cashbackAmount = StoredData.shared().locDataModel?.cashback_amount?.get() {
            cashBackAmount = cashbackAmount
            checkMarkView4.isHidden = false
            checkMarkView4.imagView.image = UIImage(named: "dinning")
            checkMarkView4.titleLbl.attributedText = vModel.getAttributedTextForcheckBoxForText5(amount: cashBackAmount!)
        }
        else {
            checkMarkView4.isHidden = true
        }
        
        bankSelectionImageView.image = UIImage(named: "check_grey_big")
        checkMarkView1.imagView.image = UIImage(named: "repay")
        checkMarkView1.titleLbl.attributedText = vModel.getAttributedTextForCheckBox1()
        checkMarkView2.imagView.image = UIImage(named: "cashback")
        checkMarkView2.titleLbl.attributedText = vModel.getAttributedTextForCheckBox2()
        checkMarkView3.setProperties(imageName: "dinning", title: vModel.getCheckMarkText3())
        checkMarkView5.setProperties(imageName: "atm-1", title: vModel.getCheckMarkText4())
        nxtButton.setRoundButtonProperties()
        nxtButton.setTitle("TAKE MONEY ON STASHFIN CARD", for: .normal)
        getCardButton.setTitle("Get your physical card", for: .normal)
        getCardButton.setUnderline()

        nxtButton.tag = 1001
        zoomInForView(animateView: stashFinCardView)
        zoomOutForView(animateView: bankAccountView)
        
        if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) ||
            !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) {
            setGetCardButton(hide: false)
        }
        else{
            setGetCardButton(hide: true)
        }
        
        if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) &&
            !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual) {
            nxtButton.setTitle("Get Stashfin Card", for: .normal)
            setGetCardButton(hide: true)
        }
    }
    
    private func setGetCardButton(hide: Bool) {
        getCardButton.isHidden = hide
        getCardButtonTop.constant = hide ? 0 : 5
        getCardButtonBottom.constant = hide ? 0 : 25
    }
    
    private func setDataForFreeLocCard(){
        titleLbl.attributedText = vModel.getAttributedTextForFreeLocCard()
        checkMarkView1.imagView.image = UIImage(named: "repay")
        checkMarkView2.imagView.image = UIImage(named: "cashback")
        checkMarkView3.imagView.image = UIImage(named: "dinning")
        checkMarkView4.imagView.image = UIImage(named: "exclusive")
    }
    
    private func setDataForFreeLocBank() {
        titleLbl.attributedText = vModel.getAttributedTextForFreeLocBank()
        checkMarkView1.imagView.image = UIImage(named: "red_cross-1")
        checkMarkView2.imagView.image = UIImage(named: "red_cross-1")
        checkMarkView3.imagView.image = UIImage(named: "red_cross-1")
    }
    
    private func setDataForNonFreeLocCard(){
        titleLbl.attributedText = vModel.getAttributedTextForNonLocCard()
        checkMarkView1.imagView.image = UIImage(named: "repay")
        checkMarkView2.imagView.image = UIImage(named: "cashback")
        checkMarkView3.imagView.image = UIImage(named: "dinning")
        checkMarkView4.imagView.image = UIImage(named: "exclusive")
    }
    
    private func setDataForNonFreeLocBank(){
        titleLbl.attributedText = vModel.getAttributedTextForFreeLocBank()
        checkMarkView1.imagView.image = UIImage(named: "red_cross-1")
        checkMarkView2.imagView.image = UIImage(named: "red_cross-1")
    }
}

// MARK :- IBACTIONS

extension CardDashBoardVC {
    
    @IBAction private func cardButtonAction(sender : UIButton) {
        nxtButton.setTitle("TAKE MONEY ON STASHFIN CARD", for: .normal)
        
        if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) &&
            !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual){
            nxtButton.setTitle("Get Stashfin Card", for: .normal)
            setGetCardButton(hide: true)
        }
        
        nxtButton.tag = 1001
        cardSelectionImageView.image = UIImage(named: "check_green")
        bankSelectionImageView.image = UIImage(named: "check_grey_big")
        checkMarkView5.isHidden = false
        
        if let free_loc_eligible = StoredData.shared().loginDataModel?.free_loc_eligible , free_loc_eligible == true  {
            checkMarkView1.isHidden = false
            setDataForFreeLocCard()
        }
        else{
            checkMarkView1.isHidden = true
            setDataForNonFreeLocCard()
        }
        
        self.view.layoutIfNeeded()
        stashFinCardView.addViewBorder(borderColor: UIColor(red: 0/255, green: 100/255, blue: 0/255, alpha: 1).cgColor  , borderWith: 1.0, borderCornerRadius: 20)
        bankAccountView.addViewBorder(borderColor: UIColor.gray.cgColor, borderWith: 1.0, borderCornerRadius: 20)
        isCard = !isCard
        zoomInForView(animateView: stashFinCardView)
        zoomOutForView(animateView: bankAccountView)
    }
    
    @IBAction private func bankButtonAction(sender : UIButton){
        if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) &&
            !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual){
            setGetCardButton(hide: true)
        }
        
        nxtButton.setTitle("TAKE MONEY IN BANK ACCOUNT", for: .normal)
        nxtButton.tag = 1002
        bankSelectionImageView.image = UIImage(named: "check_green")
        cardSelectionImageView.image = UIImage(named: "check_grey_big")
        
        if let free_loc_eligible = StoredData.shared().loginDataModel?.free_loc_eligible, free_loc_eligible == true  {
            checkMarkView5.isHidden = true
            setDataForFreeLocBank()
        }
        else{
            checkMarkView1.isHidden = true
            checkMarkView5.isHidden = true
            setDataForNonFreeLocBank()
        }
        
        self.view.layoutIfNeeded()
        
        stashFinCardView.addViewBorder(borderColor: UIColor.gray.cgColor , borderWith: 1.0, borderCornerRadius: 20)
        bankAccountView.addViewBorder(borderColor: UIColor(red: 0/255, green: 100/255, blue: 0/255, alpha: 1).cgColor , borderWith: 1.0, borderCornerRadius: 20)
        isBank = !isBank
        zoomInForView(animateView: bankAccountView)
        zoomOutForView(animateView: stashFinCardView)
    }
    
    
    @IBAction private func didTapOnGetCardButtonButton(sender: UIButton){
        vModel.callOkycStatus {[weak self] isSuccess in
            if isSuccess {
                self?.delegate?.callBack()
                self?.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    
    @IBAction private func didTapOnNxtButton(sender: UIButton) {
        if sender.tag == 1001 {
            self.dismiss(animated: true, completion: nil)
            if !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Physical) &&
                !StoredData.shared().hasCard(vendorType: .OLD, cardType: .Virtual){
                didTapOnGetCardButtonButton(sender: UIButton())
                return
            }
            CommonHandler.shared().handleLOCNavigation(showIntro: false)
        }
        else if sender.tag == 1002 {
            if StoredData.shared().checkLOCAvailable() {
                if CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.account_no).isEmpty {
                    CommonAlert.shared().showAlert(message: "Bank details not found")
                }
                else {
                    CommonHandler.shared().openGetFundsScreen()
                }
            }
        }
    }
    
    @IBAction private func didTapOnCrossButton(sender : UIButton){
        self.dismiss(animated: true, completion: nil)
    }
    
    func zoomInForView(animateView : UIView){
        UIView.animate(withDuration: 0.1, delay: 0.0, options: UIView.AnimationOptions.curveEaseIn, animations: {
            
            animateView.transform = CGAffineTransform.identity.scaledBy(x: 1.1, y: 1.1) // Scale your image
        })
    }
    
    func zoomOutForView(animateView : UIView){
        UIView.animate(withDuration: 0.1, delay: 0.0, options: UIView.AnimationOptions.curveEaseIn, animations: {
            
            animateView.transform = CGAffineTransform.identity // undo in 1 seconds
        })
    }
}


