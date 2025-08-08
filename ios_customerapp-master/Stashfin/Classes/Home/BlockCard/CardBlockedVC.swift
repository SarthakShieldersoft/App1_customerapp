//
//  CardBlockedVC.swift
//  Stashfin
//
//  Created by Mac New on 18/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CardBlockedVC: UIViewController {
    
    @IBOutlet weak var containerView: UIView!
    
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var tagView: TagListView!
    @IBOutlet weak var tagViewHeight: NSLayoutConstraint!
    
    private var textPopupView: CustomPopupView!
    
    private var arrTags: [String] = ["Yes","No"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.BLOCK_CARD_RE_APPLY.rawValue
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
        tagView.alignment = .center
        tagView.cornerRadius = 15
        tagView.paddingX = 20
        tagView.paddingY = 10
        tagView.marginX = 20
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
        
        updateTagViewHeight()
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        containerView.setCornerRadius()
        containerView.setShadow()
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Card Blocked", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nYour Stashfin Credit Line Card has already been blocked\n\n\n\nDo you want a new card?", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        titleLabel.attributedText = fullAttributedString
        
        setTagsViewProperties()
        
        submitButton.layer.cornerRadius = 25
        submitButton.layer.borderColor = UIColor.black.cgColor
        submitButton.layer.borderWidth = 1
    }
    
    @IBAction func submitButtonAction(_ sender: Any) {
        if tagView.selectedTags().isEmpty {
            CommonAlert.shared().showAlert(message: "Please select Yes/No")
            return
        }
        
        if let reasonID = tagView.selectedTags().first?.currentTitle, reasonID == "Yes" {
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "SelectCardAddressVC") as? SelectCardAddressVC {
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
        else {
            if self.textPopupView == nil
            {
                let msg = "<html><body><p>To unblock the Stashfin Credit Line Card, please contact us through the Contact-us page of App or the Stashfin Website</p></body></html>"
                
                self.textPopupView = .fromNib()
                self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                self.textPopupView.setProperties(title: "", message: msg, showCloseButton: true, showHeaderImage: true, headerImage: "card_confirmation", showNextButton: false)
                self.view.addSubview(self.textPopupView)
            }
            
            self.textPopupView.showPopup()
        }
    }
    
    private func updateTagViewHeight() {
        if let lastView = tagView.rowViews.last {
            tagViewHeight.constant = lastView.frame.origin.y + lastView.frame.size.height + 10
        }
        else {
            tagViewHeight.constant = 0
        }
    }
}

extension CardBlockedVC: TagListViewDelegate {
    func tagPressed(_ title: String, tagView: TagView, sender: TagListView) {
        sender.removeAllTags()
        addTags(selectedTag: title)
    }
}

