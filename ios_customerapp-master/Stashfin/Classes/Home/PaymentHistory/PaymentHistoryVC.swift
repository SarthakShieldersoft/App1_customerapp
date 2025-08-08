//
//  PaymentHistoryVC.swift
//  Stashfin
//
//  Created by Mac Mini on 08/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PaymentHistoryCell: UITableViewCell {
    
    @IBOutlet weak var paymentTypeLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var paymentModeLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    
    @IBOutlet weak var dotView: UIView!
    @IBOutlet weak var verticleLineView: UIView!
    @IBOutlet weak var verticleLineTopMargin: NSLayoutConstraint!
    @IBOutlet weak var verticleLineBottomMargin: NSLayoutConstraint!
    
    func setProperties(paymentType: String, paymentDate: String, paymentMode: String, amount: String, isFirst: Bool = false, isLast: Bool = false, dotColor: UIColor = Color.DARK_RED) {
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "\(amount)".formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        attributedString.append(NSAttributedString(string: "\nAmount", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        amountLabel.attributedText = attributedString
        
        paymentTypeLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        paymentTypeLabel.text = paymentType
        
        dateLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        dateLabel.text = paymentDate
        
        paymentModeLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        paymentModeLabel.text = "Mode: \(paymentMode)"
        
        verticleLineTopMargin.constant = isFirst ? 15 : 0
        verticleLineBottomMargin.constant = isLast ? 55 : 0
        
        dotView.layer.cornerRadius = 5
        dotView.layer.masksToBounds = true
        dotView.backgroundColor = dotColor
    }
}

class PaymentHistoryVC: UIViewController {
    
    private struct PaymentHistoryModel: Codable {
        let payment_type: String
        let final_received_date: String
        let payment_method: String
        let actual_payment: String
    }
    
    @IBOutlet weak var payableUiView: UIView!
    @IBOutlet weak var payableHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var paymentTableView: UITableView!
    
    @IBOutlet weak var paymentTitleLabel: UILabel!
    @IBOutlet weak var paymentAmountLabel: UILabel!
    @IBOutlet weak var payNowButton: UIButton!
    @IBOutlet weak var infoButtonWidth: NSLayoutConstraint!

    @IBOutlet weak var detailTitleLabel: UILabel!
    @IBOutlet weak var amountTileLabel: UILabel!
    
    @IBOutlet weak var noDataLabel: UILabel!
    
    @IBOutlet weak var detailOptionView: UIView!
    @IBOutlet weak var separatorView: UIView!

    
    private var paymentList = [PaymentHistoryModel]()
    private var infoPopupView: FeeDetailsPopupView!
    private var charges = [String : String]()
    private var totalAmount = ""
    
    private var offset = 0
    private var reachedEndOfItems = false

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getPaymentHistory()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PAYMENT_HISTORY.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Payment History")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        paymentTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        paymentTitleLabel.text = "Overdue Amount"
        
        paymentAmountLabel.font = CustomFont.shared().GETFONT_BOLD(30)
        
        payNowButton.titleLabel!.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        payNowButton.layer.cornerRadius = 20
        payNowButton.backgroundColor = .white
        payNowButton.setTitle("Pay Now", for: .normal)
        
        detailTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        detailTitleLabel.text = "Details"
        
        amountTileLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        amountTileLabel.text = "Amount"
        
        payableUiView.setBackgroundImage(imageName: "payment_bg")
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Data Found"
    }
    
    private func setupTableViewData() {
        
        paymentTableView.isHidden = paymentList.isEmpty
        noDataLabel.isHidden = !self.paymentTableView.isHidden
        detailOptionView.isHidden = self.paymentTableView.isHidden
        separatorView.isHidden = self.paymentTableView.isHidden
        
        let show_future_payment_banner = FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .show_future_payment_banner)
        
        if let doubleAmt = Double(self.totalAmount), doubleAmt > 0, show_future_payment_banner {
            self.payableHeightConstant.constant = 165
            self.payableUiView.isHidden = false
        }
        else {
            self.payableHeightConstant.constant = 0
            self.payableUiView.isHidden = true
        }
        
        self.paymentTableView.reloadData()
    }
    
    private func setupCharges() {
                
        var amount = 0.0
        
        for key in self.charges.keys {
            amount += Double(CommonUtils.shared().getValidatedString(string: self.charges[key])) ?? 0.0
        }
                
        self.infoButtonWidth.constant = (amount > 0) ? 30 : 0
    }
    
    private func getPaymentHistory() {
        
        guard !reachedEndOfItems else {
            return
        }
        
        let param: [String : Any] = ["mode"         : "paymentHistory",
                                     "item_count"   : offset]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_STASHEASY_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if self.offset == 0 {
                    if let charge = dictionary["charges"] as? [String : String] {
                        self.charges = charge
                    }
                    self.setupCharges()
                    
                    self.totalAmount = CommonUtils.shared().getValidatedString(string: dictionary["overdue"])
                    
                    self.paymentAmountLabel.text = "\(self.totalAmount)".formatCurrency
                }
                
                if let payments = dictionary["payments"] as? [[String: String]] {
                    
                    CommonUtils.shared().JSONtoModel(jsonObject: payments, type: [PaymentHistoryModel].self) { data in
                        self.paymentList.append(contentsOf: data)
                    }
                    
                    if payments.isEmpty {
                        self.reachedEndOfItems = true
                    }
                    else {
                        self.offset += 1
                    }
                }
                else {
                    self.reachedEndOfItems = true
                }
                
                self.setupTableViewData()
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        },
           noNetwork: { (error) in })
    }
    
    @IBAction func payNowBtn(_ sender: UIButton) {
        CommonHandler.shared().moveToPaymentScreen()
    }
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        
        if self.infoPopupView == nil {
            var arr = [KeyValueModel]()
            
            var amount = 0.0
            
            for key in self.charges.keys {
                arr.append(KeyValueModel(field: "\(key) Charge", value: CommonUtils.shared().getValidatedString(string: self.charges[key]).formatCurrency))
                amount += Double(CommonUtils.shared().getValidatedString(string: self.charges[key])) ?? 0.0
            }
            
            arr.append(KeyValueModel(field: "Total Overdue Charges", value: "\(amount)".formatCurrency))
            
            self.infoPopupView = .fromNib()
            self.infoPopupView?.setProperties(width: self.view.frame.size.width, height: self.view.frame.size.height, title: "Overdue Charges", arrList: arr)
            self.view.addSubview(self.infoPopupView)
        }
        self.infoPopupView.showPopup()
    }
}

extension PaymentHistoryVC: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.paymentList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model: PaymentHistoryModel = paymentList[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "paymentHistoryCell",for:indexPath) as! PaymentHistoryCell
        
        cell.setProperties(paymentType: model.payment_type, paymentDate: model.final_received_date, paymentMode: model.payment_method, amount: model.actual_payment, isFirst: (indexPath.row == 0), isLast: (indexPath.row == (paymentList.count - 1)))
        
        // Check if the last row number is the same as the last current data element
        if indexPath.row == self.paymentList.count - 1 {
            self.getPaymentHistory()
        }
        
        return cell
    }
}
