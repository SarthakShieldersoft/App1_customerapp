//
//  ReasonForSnoozeVC.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ReasonForSnoozeVC: UIViewController {
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var headingLabel: UILabel!
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var tagView: TagListView!
    @IBOutlet weak var tagViewHeight: NSLayoutConstraint!
    @IBOutlet weak var descriptionTVHeight: NSLayoutConstraint!

    private var arrTags = [TagModel]()
    
    struct TagModel: Codable {
        let id: String
        let reason: String
    }
    
    override func loadView() {
        super.loadView()
        getSnoozeReasonsService()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.SNOOZE_EMI_REASON.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Snooze My EMI", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func getSnoozeReasonsService() {
        
        let param: [String: Any] = ["mode" : "get_snooze_reason"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let list = dictionary["details_array"] as? [[String : String]] {
                CommonUtils.shared().JSONtoModel(jsonObject: list, type: [TagModel].self) { data in
                    self.arrTags = data
                    self.addTags(selectedTagID: -100)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Proceed", delegate: self)
        
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        headingLabel.text = "Reason for Snooze"
        
        cardView.setCornerRadius()
        cardView.layer.borderColor = Color.LIGHTER_GRAY.cgColor
        cardView.layer.borderWidth = 1
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleLabel.text = "Why do you want to Snooze your EMI?"
        
        descriptionTextView.font = CustomFont.shared().GETFONT_REGULAR(17)
        descriptionTextView.setCornerRadius()
        descriptionTextView.backgroundColor = Color.LIGHTER_GRAY
        descriptionTextView.placeholder = "Enter reason"
        
        setTagsViewProperties()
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
        tagView.selectedTextColor = .white
        tagView.selectedBorderColor = Color.DARK_RED
        tagView.tagSelectedBackgroundColor = Color.DARK_RED
        tagView.delegate = self
    }
    
    private func addTags(selectedTagID: Int) {
        
        for obj in arrTags {
            let tView = tagView.addTag(obj.reason)
            tView.tag = Int(obj.id)!
            tView.isSelected = (tView.tag == selectedTagID)
        }
        
        descriptionTVHeight.constant = (selectedTagID == 8) ? 80 : 0
        descriptionTextView.isHidden = (selectedTagID != 8)
        descriptionTextView.text = ""
        
        updateTagViewHeight()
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

extension ReasonForSnoozeVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        var reasonID: Int?
        var reasonDesc = ""
        
        let selectedTagArr = tagView.selectedTags()
        if !selectedTagArr.isEmpty  {
            reasonID = selectedTagArr.first?.tag
        }
        
        guard let id = reasonID else {
            CommonAlert.shared().showAlert(message: "Please select any reason")
            return
        }
        if !descriptionTextView.isHidden && descriptionTextView.text.count <= 10 {
            CommonAlert.shared().showAlert(message: "Please enter at least 10 characters in reason")
            return
        }
        
        reasonDesc = descriptionTextView.text
        
        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "PayToSnoozeVC") as? PayToSnoozeVC {
            vc.setReason(id: "\(id)", description: reasonDesc)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension ReasonForSnoozeVC: TagListViewDelegate {
    
    func tagPressed(_ title: String, tagView: TagView, sender: TagListView) {
        sender.removeAllTags()
        addTags(selectedTagID: tagView.tag)
    }
}
