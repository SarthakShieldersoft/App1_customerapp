//
//  BankStatementVC_New.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class BankStatementVC_New: UIViewController {
    
    @IBOutlet weak var selectBankLOV: LOVFieldView!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var addFileButton: UIButton!
    @IBOutlet weak var enterPwdView: CustomTextFieldView!
    @IBOutlet weak var passwordStaticLabel: UILabel!
    @IBOutlet weak var orLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var netbankingButton: UIButton!

    @IBOutlet weak var firstFileView: FileView!

    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var headingLabel2: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    private var textPopupView: CustomPopupView!

    private var selectedLOVDic: [String: DropDown] = [:]
    private var isSalaried: Bool!
    private var uploadedDocsID = [String]()
    private var salaryOrBusiness = ""
    
    private var landingPage = ""
    private var response: [String : Any]?
    private let TAG_BANK = 1000

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getBankList()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Bank Statement", showRightMenu: true, showReferIcon: true)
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
                        
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        headingLabel2.font = CustomFont.shared().GETFONT_BOLD(17)
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        salaryOrBusiness = self.isSalaried ? "Salary" : "Business"
        
        headingLabel.text = "Update Your \(salaryOrBusiness) Account Bank Statement"
        
        headingLabel2.text = "100% Safe & Secure"
        
        descriptionLabel.text = """
        2,50,000+ users have submitted their bank statement securely via Stashfin.
        You need to upload latest 6 months bank statement of your \(salaryOrBusiness) bank account in PDF format.
        Complete the process using Net Banking if your bank is not listed here.
        """
        
        selectBankLOV.setLOVProperties(lovListTitle: "Select Bank", tag: TAG_BANK, delegate: self, optionArray: [], showLeftIcon: true, leftIcon: "bank_grey")
        
        firstFileView.setProperties(delegate: self, parentVC: self)
        
        addFileButton.setRoundButtonProperties()
        addFileButton.setTitle("Add File", for: .normal)

        enterPwdView.setProperties(placeHolder: "Enter Statement Password", type: .Password, showLeftIcon: true, showRightIcon: false, leftIcon: "password")

        passwordStaticLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        passwordStaticLabel.text = "* It will be used only to read password protected statements."
        
        buttonView.setProperties(nextBtnTitle: "Upload", delegate: self)

        orLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        orLabel.text = "or"

        netbankingButton.setTitle("Complete using Net Banking", for: .normal)
        netbankingButton.setUnderline()
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .bank_perfios)
    }
    
    private func getBankList() {
        let param: [String: Any] = ["mode" : "getInhouseParserFormData"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let banksArray = dictionary["banks"] as? [[String : Any]] {

                let array = banksArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["inst_id"]), name: CommonUtils.shared().getValidatedString(string: obj["bank_name"]))
                }
                
                self.selectBankLOV.resetLOVWith(list: array)
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    func isBankSelected() -> Bool {
        if selectedLOVDic["\(TAG_BANK)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_BANK)
            return false
        }
        return true
    }
    
    /*
     {"status":"success","message":"Your request has been saved successfully!","landing_page":"enach","stasheasy_site":"https:\/\/dev.stashfin.com\/","enach_url":"https:\/\/dev.stashfin.com\/surl\/A6wgdSVCk6?source=app","account_no":"1111111111","ifsc_code":"UTIB0002587","bank_name":"Axis Bank","enach_skip":0,"help_video_link":"9MbyILz_WnA"}
     */
    
    @IBAction func netbankingButtonAction(_ sender: Any) {
        //Show bank statement web page
        CommonHandler.shared().loginNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "BankStatementUploadVC", storyboardName: Storyboard.USERJ2), animated: false)
    }
    
    @IBAction func addFileButtonAction(_ sender: Any) {
        
        if let view = stackView.subviews.last as? FileView, !view.isDocUploaded {
            CommonAlert.shared().showAlert(message: ToastMessages.UPLOAD_DOC_FIRST)
            return
        }
        else if self.uploadedDocsID.count >= 12 {
            CommonAlert.shared().showAlert(message: ToastMessages.UPLOAD_STMT_LIMIT)
            return
        }
        
        let view = FileView()
        stackView.addArrangedSubview(view)
        view.setProperties(delegate: self, parentVC: self)
    }
    
    private func uploadBankStatement() {
        let param: [String: Any] = ["mode"      : "bankStatementUploadStashfin",
                                    "password"  : enterPwdView.getFieldValue(),
                                    "doc_ids"   : self.uploadedDocsID.joined(separator: ","),
                                    "inst_id"   : selectedLOVDic["\(TAG_BANK)"]?.code ?? ""]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    
                    self.response = dictionary
                    self.landingPage = page
                    
                    if self.textPopupView == nil
                    {
                        let msg = "<html><body><center>Your \(self.salaryOrBusiness) account bank statement has been uploaded successfully.</center></body></html>"

                        self.textPopupView = .fromNib()
                        self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
                        self.textPopupView.setProperties(title: "Thank you!", message: msg, delegate: self, showHeaderImage: true, headerImage: "thankyou_round", showNextButton: true, nextButtonTitle: "Next")
                        self.view.addSubview(self.textPopupView)
                    }
                    
                    self.textPopupView.showPopup()

                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension BankStatementVC_New: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        CommonHandler.shared().navigateToScreen(id: self.landingPage, response: self.response)
    }
}

extension BankStatementVC_New: NextButtonDelegate {
    func nextButtonAction(tag: Int)
    {
        if self.uploadedDocsID.isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.UPLOAD_DOC)
            return
        }
        
        uploadBankStatement()
    }
}

extension BankStatementVC_New: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj        
    }
}

extension BankStatementVC_New: FileViewDelegate {
   
    func updateDocID(docID: String) {
        self.uploadedDocsID.append(docID)
    }
    
}
