//
//  FuturePaymentVC.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class FuturePaymentVC: UIViewController {
    
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var payNowButton: UIButton!
    @IBOutlet weak var infoButtonWidth: NSLayoutConstraint!
    @IBOutlet weak var topSpacingView: UIView!
    @IBOutlet weak var bottomSpacingView: UIView!
    
    @IBOutlet weak var stepsView: UIView!
    @IBOutlet weak var allBillsButton: UIButton!
    @IBOutlet weak var consolidatedEMISButton: UIButton!
    @IBOutlet weak var allLoansButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var noDataLabel: UILabel!
    
    private struct Bill: Codable {
        let amount: String?
        let date: String?
        let status: String?
        let loan_id: String?
    }
    
    private var preSelectedTab = "1" //“1”(allBillsTab) / “2”(consolidatedEmiTab) / “3”(allLoansTab)
    
    private var emiDue = ""
    private var billDue = ""

    private var infoPopupView: FeeDetailsPopupView!
    private var loanModelArray = [FuturePaymentModel.Loan]()
    private var billModelArray = [Bill]()
    private var emiModelArray = [FuturePaymentModel.Statement]()
    private var enterEmailPopUp: EnterEmailPopUp!
    private var selectedLoanID: String?

    private var offsetBill = 0
    private var reachedEndOfItemsBill = false

    private var offsetLoan = 0
    private var reachedEndOfItemsLoan = false

    private var offsetEMI = 0
    private var reachedEndOfItemsEMI = false
    
    private let SEND_ON_EMAIL_TAG       = 1000
    private let SEND_NOC_IN_EMAIL_TAG   = 1001


    override func loadView() {
        super.loadView()
        getAllEMIs(sync: false)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Future Payments", showBack: true, showMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    func setData(preSelectedTab: String) {
        if preSelectedTab == "1" || preSelectedTab == "2" || preSelectedTab == "3" {
            self.preSelectedTab = preSelectedTab
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        tableView.register(UINib(nibName: "AllBillsTVCell", bundle: nil), forCellReuseIdentifier: "AllBillsTVCell")
        tableView.tableFooterView = UIView()
        
        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        staticLabel1.text = "Total Payble Amount"
        
        amountLabel.font = CustomFont.shared().GETFONT_BOLD(30)
        showHideHeader()
        
        payNowButton.titleLabel!.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        payNowButton.layer.cornerRadius = 20
        payNowButton.backgroundColor = .white
        payNowButton.setTitle("Pay Now", for: .normal)
        
        headerView.setBackgroundImage(imageName: "payment_bg")
        
        // Steps properties
        
        stepsView.layer.masksToBounds = true
        stepsView.layer.cornerRadius = 20
        
        allBillsButton.setTitle("All Bills", for: .normal)
        allLoansButton.setTitle("All Loans", for: .normal)
        consolidatedEMISButton.setTitle("Consolidated EMIs", for: .normal)
        
        setCommonButtonProperties(btn: allBillsButton)
        setCommonButtonProperties(btn: allLoansButton)
        setCommonButtonProperties(btn: consolidatedEMISButton)
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Records Found"
        
        if self.preSelectedTab == "3" {
            allLoansButton.sendActions(for: .touchUpInside)
        }
        else if self.preSelectedTab == "2" {
            consolidatedEMISButton.sendActions(for: .touchUpInside)
        }
        else {
            allBillsButton.sendActions(for: .touchUpInside)
        }
    }
    
    private func setupTableViewData() {
        
        if allBillsButton.isSelected {
            tableView.isHidden = billModelArray.isEmpty
        }
        else if consolidatedEMISButton.isSelected {
            tableView.isHidden = emiModelArray.isEmpty
        }
        else if allLoansButton.isSelected {
            tableView.isHidden = loanModelArray.isEmpty
        }
        
        noDataLabel.isHidden = !tableView.isHidden
        self.tableView.reloadData()
    }
    
    private func setCommonButtonProperties(btn: UIButton) {
        btn.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        btn.titleLabel?.textAlignment = .center
        btn.titleLabel?.numberOfLines = 2
        
        btn.setTitleColor(.black, for: .normal)
        btn.setTitleColor(.white, for: .selected)
    }
    
    private func setSelectedStepButtonProperties(btn: UIButton) {
        btn.backgroundColor = Color.DARK_RED
        btn.isSelected = true
    }
    
    private func resetStepButtonsProperties(btn: UIButton) {
        btn.backgroundColor = .white
        btn.isSelected = false
    }
    
    private func showHideHeader(totalOverdue: Double = 0.0) {
        amountLabel.text = "\(totalOverdue)".formatCurrency

        let show_future_payment_banner = FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .show_future_payment_banner)

        let show = (totalOverdue > 0) && show_future_payment_banner
        
        infoButtonWidth.constant = show ? 30 : 0
        topSpacingView.isHidden = !show
        staticLabel1.isHidden = !show
        amountLabel.isHidden = !show
        payNowButton.isHidden = !show
        bottomSpacingView.isHidden = !show
    }
    
    @IBAction func payNowButton(_ sender: Any) {
        CommonHandler.shared().moveToPaymentScreen()
    }
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        
        if self.billDue.isEmpty && self.emiDue.isEmpty {
            return
        }
        
        var arr = [KeyValueModel]()
        if !self.billDue.isEmpty {
            arr.append(KeyValueModel(field: "Bill Amount", value: self.billDue.formatCurrency))
        }
        if !self.emiDue.isEmpty {
            arr.append(KeyValueModel(field: "EMI Amount", value: self.emiDue.formatCurrency))
        }
        
        if self.infoPopupView == nil {
            self.infoPopupView = .fromNib()
            self.infoPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, title: "Total Payable Amount", arrList: arr)
            self.view.addSubview(self.infoPopupView)
        }
        
        //Condition arrise when response from service is not received and popup intialized
        self.infoPopupView.reloadData(arrList: arr)
        self.infoPopupView.showPopup()
    }
    
    private func setButtonSelection(btn: UIButton) {
        resetStepButtonsProperties(btn: allBillsButton)
        resetStepButtonsProperties(btn: consolidatedEMISButton)
        resetStepButtonsProperties(btn: allLoansButton)
        
        setSelectedStepButtonProperties(btn: btn)
    }
    
    @IBAction func stepsButtonAction(_ sender: UIButton) {
        if !sender.isSelected {
            switch sender
            {
            case allBillsButton:
                billModelArray.removeAll()
                reachedEndOfItemsBill = false
                offsetBill = 0
                allBillsApi()
                
            case consolidatedEMISButton:
                emiModelArray.removeAll()
                reachedEndOfItemsEMI = false
                offsetEMI = 0
                getAllEMIs()
                
            case allLoansButton:
                loanModelArray.removeAll()
                reachedEndOfItemsLoan = false
                offsetLoan = 0
                allLoansApi()
                
            default:
                break
            }
        }
    }
    
    private func allLoansApi(){
        
        guard !reachedEndOfItemsLoan else {
            return
        }
        
        let param: [String : Any] = ["mode"         : "consolidatedEmisDetails",
                                     "item_count"   : offsetLoan]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let loans = dictionary["loans"] as? [[String: Any]] {
                CommonUtils.shared().JSONtoModel(jsonObject: loans, type: [FuturePaymentModel.Loan].self) { data in
                    self.loanModelArray.append(contentsOf: data)
                }
                
                if loans.isEmpty {
                    self.reachedEndOfItemsLoan = true
                }
                else {
                    self.offsetLoan += 1
                }
            }
            else {
                self.reachedEndOfItemsLoan = true
            }
            
            self.setButtonSelection(btn: self.allLoansButton)
            self.setupTableViewData()
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func allBillsApi() {
        
        guard !reachedEndOfItemsBill else {
            return
        }
        
        let param: [String : Any] = ["mode"         : "allBills",
                                     "item_count"   : offsetBill]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let bills = dictionary["bills"] as? [[String: Any]] {
                CommonUtils.shared().JSONtoModel(jsonObject: bills, type: [Bill].self) { data in
                    self.billModelArray.append(contentsOf: data)
                }
                
                if bills.isEmpty {
                    self.reachedEndOfItemsBill = true
                }
                else {
                    self.offsetBill += 1
                }
            }
            else {
                self.reachedEndOfItemsBill = true
            }
            
            self.setButtonSelection(btn: self.allBillsButton)
            self.setupTableViewData()
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    private func getAllEMIs(sync: Bool = true) {
        
        guard !reachedEndOfItemsEMI else {
            return
        }
        
        let param: [String : Any] = ["mode"         : "outgoingEmis",
                                     "item_count"   : offsetEMI]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: FuturePaymentModel.ConsolidatedEMIs.self) { data in
                    
                    if self.offsetEMI == 0 {
                        if let emi = data.emi_due {
                            self.emiDue = "\(emi)"
                        }
                        
                        if let bill = data.bill_due {
                            self.billDue = bill
                        }
                        
                        if let due = data.due {
                            self.showHideHeader(totalOverdue: due)
                        }
                    }
                    
                    if let statements = data.statement, !statements.isEmpty {
                        self.emiModelArray.append(contentsOf: statements)
                    
                        self.offsetEMI += 1
                    }
                    else {
                        self.reachedEndOfItemsEMI = true
                    }
                }
            }
            else {
                self.reachedEndOfItemsEMI = true
            }
            
            if sync {
                self.setButtonSelection(btn: self.consolidatedEMISButton)
                self.setupTableViewData()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }

    private func sendEmailService(emailID: String){
        let param: [String : Any] = ["mode"         : "loan_agreement_email",
                                     "loan_id"      : self.selectedLoanID ?? "",
                                     "is_download"  : false,
                                     "email"        : emailID]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
    
    private func sendNOCEmailService(emailID: String){
        let param: [String : Any] = ["mode"         : "send_noc_email",
                                     "loan_id"      : self.selectedLoanID ?? "",
                                     "download"     : "0",
                                     "email"        : emailID]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL + "send_noc_email", paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["msg"]))
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
    
    private func downloadService(){
        
        Webservices.shared().showLoader(showLoader: true)

        let param: [String : Any] = ["mode"         : "loan_agreement_email",
                                     "loan_id"      : self.selectedLoanID ?? "",
                                     "is_download"  : true]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    guard let pdfUrl = dictionary["loan_agrements"] as? String, !pdfUrl.isEmpty, let url = URL(string: pdfUrl) else {
                        Webservices.shared().hideLoader(hideLoader: true)

                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["loan_agrements"]))
                        return
                    }
                    
                    self.savePDF(url: url)
                }
            }
            
        }, failure: { (error, responseObj) in
            
            Webservices.shared().hideLoader(hideLoader: true)

            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            Webservices.shared().hideLoader(hideLoader: true)
        })
    }
    
    private func downloadNOCService(){
        
        Webservices.shared().showLoader(showLoader: true)

        let param: [String : Any] = ["mode"         : "send_noc_email",
                                     "loan_id"      : self.selectedLoanID ?? "",
                                     "download"     : "1"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL + "send_noc_email", paramaters: param, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    guard let pdfUrl = dictionary["loan_agrements"] as? String, !pdfUrl.isEmpty, let url = URL(string: pdfUrl) else {
                        Webservices.shared().hideLoader(hideLoader: true)

                        CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["loan_agrements"]))
                        return
                    }
                                        
                    CommonHandler.shared().downloadAndSavePDF(url: url, fileName: "NocCert_\(self.selectedLoanID ?? "").pdf")
                }
            }
            
        }, failure: { (error, responseObj) in
            
            Webservices.shared().hideLoader(hideLoader: true)

            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            Webservices.shared().hideLoader(hideLoader: true)
        })
    }
    
    private func savePDF(url: URL) {
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-ddHHmmss"
        
        let dateString = formatter.string(from: Date())
        var fileName = ""
        
        if let cid = StoredData.shared().getCustomerID() {
            fileName = "statement_\(cid)_\(dateString).pdf"
        }
        else {
            fileName = "statement_customerId_\(dateString).pdf"
        }
        
        CommonHandler.shared().downloadAndSavePDF(url: url, fileName: fileName)
    }
}

extension FuturePaymentVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if allBillsButton.isSelected {
            return billModelArray.count
        }
        else if consolidatedEMISButton.isSelected {
            return emiModelArray.count
        }
        else if allLoansButton.isSelected {
            return loanModelArray.count
        }
        return 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if allBillsButton.isSelected {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllBillsTVCell") as! AllBillsTVCell
            let model = billModelArray[indexPath.row]
            cell.setProperties(date: CommonUtils.shared().getValidatedString(string: model.date), amount: CommonUtils.shared().getValidatedString(string: model.amount), status: CommonUtils.shared().getValidatedString(string: model.status))
            
            // Check if the last row number is the same as the last current data element
            if indexPath.row == self.billModelArray.count - 1 {
                self.allBillsApi()
            }
            
            return cell
        }
        else if consolidatedEMISButton.isSelected {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AllBillsTVCell") as! AllBillsTVCell
            let model = emiModelArray[indexPath.row]
            
            cell.setProperties(date: CommonUtils.shared().getValidatedString(string: model.emi_date), amount: CommonUtils.shared().getValidatedString(string: model.amount), status: CommonUtils.shared().getValidatedString(string: model.status), cellType: .emi, showNext: true)
            
            // Check if the last row number is the same as the last current data element
            if indexPath.row == self.emiModelArray.count - 1 {
                self.getAllEMIs()
            }
            
            return cell
        }
        else if allLoansButton.isSelected {
            
            let identifier = "AllLoansTVCell_\(indexPath.row)"
            var cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? AllLoansTVCell
            
            if cell == nil {
                tableView.register(UINib(nibName: "AllLoansTVCell", bundle: nil), forCellReuseIdentifier: identifier)
                cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? AllLoansTVCell
                cell?.hideView(isHide: true)
            }
            
            let model = loanModelArray[indexPath.row]
            cell?.setProperties(data: model, delegate: self, cellIndex: indexPath.row)
            
            // Check if the last row number is the same as the last current data element
            if indexPath.row == self.loanModelArray.count - 1 {
                self.allLoansApi()
            }
            
            return cell!
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if consolidatedEMISButton.isSelected {
            
            let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
            
            if let vc = st.instantiateViewController(withIdentifier: "OutgoingEmiVC") as? OutgoingEmiVC {
                let model = emiModelArray[indexPath.row]
                let month = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.emi_date, outputFormat: "MMMM")
                
                vc.setData(data: model.data!, month: month)
                CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
            }
        }
    }
}

extension FuturePaymentVC: AllLoansTVCellDelegate {
    func sendNOCEmailAction(loanID: String?) {
        self.selectedLoanID = loanID
        
        self.enterEmailPopUp = .fromNib()
        self.enterEmailPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, buttonTitle: "Send NOC Document", tag: SEND_NOC_IN_EMAIL_TAG)
        self.view.addSubview(self.enterEmailPopUp)
        self.enterEmailPopUp.showPopup()
    }
    
    func downloadNOCAction(loanID: String?) {
        self.selectedLoanID = loanID
        downloadNOCService()
    }
    
    func reloadTable() {
        self.tableView.reloadData()
    }
    
    func sendEmailAction(loanID: String?) {
        self.selectedLoanID = loanID
        
        self.enterEmailPopUp = .fromNib()
        self.enterEmailPopUp.doInitialConfigurations(width: self.view.frame.size.width, height: self.view.frame.size.height, delegate: self, buttonTitle: "Send Loan Agreement", tag: SEND_ON_EMAIL_TAG)
        self.view.addSubview(self.enterEmailPopUp)
        self.enterEmailPopUp.showPopup()
    }
    
    func downloadAction(loanID: String?) {
        self.selectedLoanID = loanID
        
        downloadService()
    }
}

extension FuturePaymentVC : EnterEmailPopUpDelegate {
    
    func didTapOnApplyButton(emailId: String, tag: Int) {
        didTapOnCloseButton()
        
        if tag == SEND_ON_EMAIL_TAG {
            sendEmailService(emailID: emailId)
        }
        else if tag == SEND_NOC_IN_EMAIL_TAG {
            sendNOCEmailService(emailID: emailId)
        }
    }
    
    func didTapOnCloseButton() {
        enterEmailPopUp.removeFromSuperview()
    }
}
