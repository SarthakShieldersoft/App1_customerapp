//
//  BlockCardVC.swift
//  Stashfin
//
//  Created by Mac Mini on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class BlockCardVC: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var textView: UITextView!
    
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var tagView: TagListView!
    @IBOutlet weak var tagViewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var cardView: CustomCardView!
    @IBOutlet weak var descriptionTextView: UITextView!
    
    private var textPopupView: CustomPopupView!
    
    private var arrTags: [String] = ["Card Lost","Card Damaged","Card Stolen","Don't want to use","Other"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.BLOCK_CARD.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Block Card" , showBack: true , showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setTagsViewProperties() {
        tagView.textFont = CustomFont.shared().GETFONT_REGULAR(15)
        tagView.textColor = .darkGray
        tagView.tagBackgroundColor = Color.LIGHTER_GRAY
        tagView.alignment = .left
        tagView.cornerRadius = 15
        tagView.paddingX = 10
        tagView.paddingY = 10
        tagView.marginX = 10
        tagView.marginY = 10
        tagView.borderWidth = 1
        tagView.borderColor = .lightGray
        tagView.selectedTextColor = Color.DARK_RED
        tagView.selectedBorderColor = Color.DARK_RED
        tagView.delegate = self
        
        addTags()
    }
    
    private func addTags(selectedTag: String = "") {
        
        for obj in arrTags {
            tagView.addTag(obj).isSelected = (obj == selectedTag)
        }
        
        descriptionTextView.isHidden = (selectedTag != "Other")
        descriptionTextView.text = ""
        
        updateTagViewHeight()
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        containerView.setCornerRadius()
        containerView.setShadow()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = "Why do you want to block your card?"
        
        descriptionTextView.font = CustomFont.shared().GETFONT_REGULAR(17)
        descriptionTextView.setCornerRadius()
        descriptionTextView.backgroundColor = Color.LIGHTER_GRAY
        descriptionTextView.placeholder = "Enter reason"
        
        setRespectiveCardView(model: StoredData.shared().cardDataModel?.cards?.physical)
        setTagsViewProperties()
        
        submitButton.layer.cornerRadius = 25
        submitButton.layer.borderColor = UIColor.black.cgColor
        submitButton.layer.borderWidth = 1
    }
    
    private func setRespectiveCardView(model: LoanModel.CardModel.Cards.PhysicalVirtualModel?) {
        let name = CommonUtils.shared().getValidatedString(string: StoredData.shared().cardDataModel?.card_details?.name).uppercased()
        
        let number = CommonUtils.shared().getValidatedString(string: model?.card_no)
        
        let expiry = CommonUtils.shared().getValidatedString(string: model?.expiry_month) + "/" + CommonUtils.shared().getValidatedString(string: model?.expiry_year)
        
        cardView.setProperties(name: name, cardNumber: number, expiry: expiry, cvv: "", cardType: .Physical, showCardBanner: false)
    }
    
    @IBAction func submitButtonAction(_ sender: Any) {
        
        if tagView.selectedTags().isEmpty {
            CommonAlert.shared().showAlert(message: "Please select any reason")
            return
        }
        if !descriptionTextView.isHidden && descriptionTextView.text.count <= 10 {
            CommonAlert.shared().showAlert(message: "Please enter at least 10 characters in reason")
            return
        }
        
        if self.textPopupView == nil
        {
            let msg = "<html><body><p>Please note that once your card is blocked, it can take upto 3 working days to get it unlocked</p></body></html>"
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Are you sure you want to block your card?", message: msg, delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "card_confirmation", showNextButton: true, nextButtonTitle: "Confirm")
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func updateTagViewHeight() {
        if let lastView = tagView.rowViews.last {
            tagViewHeight.constant = lastView.frame.origin.y + lastView.frame.size.height + 10
        }
        else {
            tagViewHeight.constant = 0
        }
    }
    
    private func requestToBlockCardService(reasonID: String, reason: String) {
        let param: [String : String] = ["mode"          : "requestForBlockCard",
                                        "reason_code"   : reasonID,
                                        "reason"        : reason]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    //Update card details
                    Webservices.shared().getCardDetailsFromServer { isSuccess in }
                    
                    let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "CardBlockedVC") as? CardBlockedVC {
                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
}

extension BlockCardVC: TagListViewDelegate {
    func tagPressed(_ title: String, tagView: TagView, sender: TagListView) {
        sender.removeAllTags()
        addTags(selectedTag: title)
    }
}

extension BlockCardVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        
        if let reasonID = tagView.selectedTags().first?.currentTitle {
            requestToBlockCardService(reasonID: reasonID, reason: descriptionTextView.text)
        }
    }
}



