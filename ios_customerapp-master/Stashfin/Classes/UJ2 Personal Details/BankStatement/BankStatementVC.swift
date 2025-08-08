//
//  BankStatementVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class BankStatementVC: UIViewController {
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var skipButton: UIButton!
    
    @IBOutlet weak var passwordLbl: UILabel!
    @IBOutlet weak var netBankingLbl: UILabel!
    @IBOutlet weak var selectBankLbl: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var headingLabel2: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!

    private var isSalaried: Bool!
    private var textPopupView : CustomPopupView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
//        checkBankStatus()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showRightMenu: true , isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setData(isSalaried: Bool = true) {
        self.isSalaried = isSalaried
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
        skipButton.setTitle("My Bank is Not Listed", for: .normal)
        skipButton.setUnderline()
        skipButton.isHidden = (StoredData.shared().loginDataModel?.skip == 1) ? false : true
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(25)
        
        let salaryOrBusiness =  self.isSalaried ? "Salary" : "Business"
        
        headingLabel.text = "Upload Your\n\(salaryOrBusiness) Account\nBank Statement"
        headingLabel.textColor = Color.DARK_BLUE
        headingLabel.font = CustomFont.shared().GETFONT_REGULAR(30)
        
        headingLabel2.text = "100% Safe & Secure"
        headingLabel2.font = CustomFont.shared().GETFONT_BOLD(27)
        headingLabel2.textColor = Color.DARK_BLUE
        
        descriptionLabel.text = "Enter your Net Banking\nCredentials."
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(20)
        selectBankLbl.text = "Select Bank"
        selectBankLbl.font = CustomFont.shared().GETFONT_REGULAR(20)
        netBankingLbl.text = "Net Banking Id"
        netBankingLbl.font = CustomFont.shared().GETFONT_REGULAR(20)
        passwordLbl.text = "Password"
        passwordLbl.font = CustomFont.shared().GETFONT_REGULAR(20)
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .bank_perfios)
    }
    
    private func moveNext(page: Any?) {
        if let page = page as? String {
            CommonHandler.shared().navigateToScreen(id: page)
        }
        else {
            CommonHandler.shared().navigateToScreen(id: LandingPage.DOCUMENTS_SALARY)
        }
    }
    
    private func pushViewCOntroller(){
        CommonHandler.shared().loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BankStatementUploadVC", storyboardName: Storyboard.USERJ2), animated: false)
    }
    
    private func showPopUp(){
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
            self.textPopupView.setRoundCornersForHeaderImage()
        }
        
        self.textPopupView.setProperties(title: "Complete using Net Banking", message: "Select the net-banking option<br>to get higher limit" , delegate: self, showCloseButton: true, showHeaderImage: true, headerImage: "eNachIcon", showNextButton: true, nextButtonTitle: "Continue", enableNextButton: true, enableDismissOnTouch: true, tag: 1000)
        self.textPopupView.setAlignmentForMessageText(alignment: .center)
        self.textPopupView.showPopup()
    }
    
    func checkBankStatus() {
        var param: [String: Any] = ["mode" : "bank_statement"]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    if let isSkip = dictionary["skip"] as? Int, isSkip == 1 {
                        //show "My Bank is Not Listed" button
                        self.skipButton.isHidden = false
                    }
                    else {
                        self.moveNext(page: dictionary["landing_page"])
                    }
                }
                else {
                    self.moveNext(page: dictionary["landing_page"])
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "error" {
                    self.moveNext(page: dictionary["landing_page"])
                }
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    /*
     {"status":"success","message":"Your request has been saved successfully!","landing_page":"enach","stasheasy_site":"https:\/\/dev.stashfin.com\/","enach_url":"https:\/\/dev.stashfin.com\/surl\/A6wgdSVCk6?source=app","account_no":"1111111111","ifsc_code":"UTIB0002587","bank_name":"Axis Bank","enach_skip":0,"help_video_link":"9MbyILz_WnA"}
     */
    
    @IBAction func skipButtonAction(_ sender: Any) {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
            self.textPopupView.setRoundCornersForHeaderImage()
        }
        
        self.textPopupView.setProperties(title: "Online Banking is Mandatory!", message: "Banking verification is an important part of our process to ensure you get the best offer in terms of amount & rates. We may not be able to get you approved without this step." , delegate: self, showHeaderImage: true, headerImage: "eNachIcon", nextButtonTitle: "Continue", showCancelButton: true, cancelButtonTitle: "I will do it later", tag: 5000)
        self.textPopupView.setAlignmentForMessageText(alignment: .center)
        self.textPopupView.showPopup()
    }
}

extension BankStatementVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        showPopUp()
    }
}

extension BankStatementVC : CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        
        if tag == 5001 {
            Webservices.shared().callBankStatementSkipService()
        }
        else if tag == 1000 {
            pushViewCOntroller()
        }
    }
}
