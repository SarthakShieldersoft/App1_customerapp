//
//  MyRewardsVC.swift
//  Stashfin
//
//  Created by Mac New on 02/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class MyRewardsVC: UIViewController {
    
    @IBOutlet weak var totalRewardsLabel: UILabel!
    @IBOutlet weak var rewardsPointLabel: UILabel!
    @IBOutlet weak var rewardInfoView: UIView!
    @IBOutlet weak var getVouchersButton: UIButton!
    @IBOutlet weak var redeemButton: UIButton!
    @IBOutlet weak var segmentedView: UIView!
    @IBOutlet weak var referralButton: UIButton!
    @IBOutlet weak var stashPointsButton: UIButton!
    @IBOutlet weak var countView: UIView!
    @IBOutlet weak var countKeyLabel: UILabel!
    @IBOutlet weak var countValueLabel: UILabel!

    @IBOutlet weak var referralStashPointsSV: UIStackView!
    @IBOutlet weak var bgScrollView: UIScrollView!
    @IBOutlet weak var listCollectionView: UIView!
    @IBOutlet weak var referralCollectionView: MRReferralCollectionView!
    @IBOutlet weak var stashListView: MRStashPointsTableView!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var listCollectionViewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var stackView2Height: NSLayoutConstraint!
    @IBOutlet weak var stackView1Height: NSLayoutConstraint!
    @IBOutlet weak var headerViewHeight: NSLayoutConstraint!
    @IBOutlet weak var stackViewHeight: NSLayoutConstraint!
    
    private var textPopupView: CustomPopupView!
    private var rewardResponse: RewardModel?
    private var stashPointsResponse: StashPointsModel?
    
    private var stashPointsGroupDataArray = [StashPointsSectionModel]()
    
    struct StashPointsModel: Codable {
        let total_cash_points: Double
        let redeem_emi: Bool?
        let redeem_voucher: Bool?
        let cashback_transactions: [CashbackTxnModel]?
        let total_redeem_CB_point: Double?
    }
    
    struct CashbackTxnModel: Codable {
        let name: String
        let date: String
        let transaction_id: String
        let amount: MetadataType
        let cashback: MetadataType
        let cashback_amount: MetadataType
        let cb_point: MetadataType
        let txn_month_year: String
    }
    
    struct StashPointsSectionModel: Codable {
        let title: String
        let list: [CashbackTxnModel]
    }
    
    struct RewardModel: Codable {
        let total_refer: Int?
        let redeem_eligible: Bool?
        let redeem_msg: String?
        let total_points: Double?
        let image_url: String?
        var points_table: [PointTableModel]?
        let redeem_emi: Bool?
        let redeem_voucher: Bool?
        let status: Bool?
        let message: String?
        
        struct PointTableModel: Codable {
            let id: String?
            let payout_amount: String?
            let redeem: String?
            let received: String?
            let type: String?
            let lock_status: String?
            let paid_amount: String?
            let type_text: String?
            let icon: String?
            let available_balance: Double?
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        if StoredData.shared().loginDataModel?.cb_intro?.get() == "1" {
            getStashPointsDataService()
        }
        
        getReferalDataService(autoHandleLoader: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.REWARDS_CLUB.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "My Scratch Card", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: false, showReferIcon: false, isFromLoyality: false)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "My Rewards", showBack: true, uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        
        headerViewHeight.constant = 0
        stackViewHeight.constant = 0
        stackView1Height.constant = 0
        stackView2Height.constant = 0
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Total Reward Points", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        totalRewardsLabel.attributedText = fullAttributedString
        
        rewardsPointLabel.font = CustomFont.shared().GETFONT_BOLD(30)
        rewardsPointLabel.isHidden = true //SA-527 : as parent view height is already fixed to zero
        
        getVouchersButton.setTitle("Get Vouchers", for: .normal)
        getVouchersButton.setTitleColor(Color.DARK_RED, for: .normal)
        getVouchersButton.layer.masksToBounds = true
        getVouchersButton.layer.cornerRadius = getVouchersButton.frame.size.height/2
        getVouchersButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        if StoredData.shared().loginDataModel?.landing_page == LandingPage.PROFILE {
            redeemButton.setTitle("Redeem Now", for: .normal)
            redeemButton.setTitleColor(Color.DARK_RED, for: .normal)
            redeemButton.layer.masksToBounds = true
            redeemButton.layer.cornerRadius = redeemButton.frame.size.height/2
            redeemButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        }
        else {
            redeemButton.isHidden = true
        }
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        
        if StoredData.shared().loginDataModel?.cb_intro?.get() == "1" {
            referralButton.isSelected = true
            stashPointsButton.isSelected = false
            
            segmentedView.setShadow()
            
            // Delay execution of block
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                DispatchQueue.main.async {
                    self.referralButton.setRoundTabButtonProperties(isLeftRound: true, title: "Referral")
                    self.stashPointsButton.setRoundTabButtonProperties(isLeftRound: false, title: "StashPoints")
                }
            }
            
            countKeyLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
            countValueLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        }
        else {
            segmentedView.isHidden = true
        }
        
        // Delay execution of block
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            DispatchQueue.main.async {
                self.listCollectionViewHeight.constant = self.bgScrollView.frame.size.height - self.listCollectionView.frame.origin.y
            }
        }
    }
    
    private func getTotalRewardsPoints() -> Double {
        var totalPoints: Double = 0
        
        if let points = self.rewardResponse?.total_points {
            totalPoints += points
        }
        
        if let points = self.stashPointsResponse?.total_cash_points {
            totalPoints += points
        }
        
        return totalPoints
    }
    
    private func setTotalRewardsPointsInHeader() {
        self.rewardsPointLabel.text = String(format: "%.0f", getTotalRewardsPoints())
    }
    
    private func setReferralData() {
        
        setTotalRewardsPointsInHeader()
        
        self.rewardResponse?.points_table?.sort { ( $0.received ?? "" < $1.received ?? "" ) }
        self.rewardResponse?.points_table?.sort { ( $0.redeem ?? "" < $1.redeem ?? "" ) }

        self.referralCollectionView.setProperties(delegate: self, array: self.rewardResponse?.points_table, iconBaseURL: self.rewardResponse?.image_url)
        
        referralButtonAction(referralButton)
    }
    
    private func setGroupMonthWiseStashPointsData()
    {
        setTotalRewardsPointsInHeader()
        
        if let rawArray = self.stashPointsResponse?.cashback_transactions, !rawArray.isEmpty {
            
            let monthlyTransactionDic = Dictionary(grouping: rawArray) { model -> String in
                return CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: model.txn_month_year, outputFormat: "MMM yyyy")
            }
            
            self.stashPointsGroupDataArray = []
            
            monthlyTransactionDic.keys.forEach { key in
                
                self.stashPointsGroupDataArray.append(StashPointsSectionModel(title: key, list: monthlyTransactionDic[key] ?? []))
            }
            
            self.stashPointsGroupDataArray.sort( by: { formatter.date(from: $0.title)! > formatter.date(from: $1.title)! })
            
            self.stashListView.setProperties(array: self.stashPointsGroupDataArray)
        }
    }
    
    private let formatter : DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "MMM yyyy"
        return df
    }()
    
    @IBAction func referralButtonAction(_ sender: UIButton) {
        if !referralButton.isSelected {
            referralButton.onChangeTabSelection()
            stashPointsButton.onChangeTabSelection()
        }
        
        manageNoDataLabel()
    }
    
    @IBAction func stashPointsButtonAction(_ sender: UIButton) {
        if !stashPointsButton.isSelected {
            referralButton.onChangeTabSelection()
            stashPointsButton.onChangeTabSelection()
        }
        
        manageNoDataLabel()
    }
    
    private func manageNoDataLabel() {
        
        if self.referralButton.isSelected {
            stashListView.isHidden = true
            
            if let data = self.rewardResponse?.points_table, !data.isEmpty {
                referralCollectionView.isHidden = false

                self.countKeyLabel.text = "Total Referral Points:"

                if let points = self.rewardResponse?.total_points {
                    self.countValueLabel.text = String(format: "%.0f", points)
                }
                else {
                    self.countValueLabel.text = "0"
                }
            }
            else {
                referralCollectionView.isHidden = true
            }

            noDataLabel.isHidden = !referralCollectionView.isHidden
            countView.backgroundColor = .white

            noDataLabel.text = "No Records Found"
        }
        else {
            referralCollectionView.isHidden = true
            stashListView.isHidden = self.stashPointsGroupDataArray.isEmpty
            noDataLabel.isHidden = !stashListView.isHidden
            countView.backgroundColor = Color.LIGHT_GRAY
            
            noDataLabel.text = "No Transaction Found"

            self.countKeyLabel.text = "Total StashPoints:"

            if let points = self.stashPointsResponse?.total_cash_points {
                self.countValueLabel.text = String(format: "%.0f", points)
            }
            else {
                self.countValueLabel.text = "0"
            }
        }
    }
        
    @IBAction func getVouchersButtonClicked(_ sender: Any) {

        if self.rewardResponse?.redeem_voucher == false {
            CommonAlert.shared().showAlert(message: "You are currently not eligible to redeem your reward amount")
        }
        else if getTotalRewardsPoints() <= 0 {
            CommonAlert.shared().showAlert(message: "No amount to redeem")
        }
        else {
            if StoredData.shared().getRedeemPercentile(redeemValue: getTotalRewardsPoints(), emiVoucherAmount: Double(StoredData.shared().redeemMultipleAmount)) > 0
            {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ChooseVoucherVC", storyboardName: Storyboard.HOME), animated: true)
            }
            else {
                CommonAlert.shared().showAlert(message: "Earn \(StoredData.shared().redeemMultipleAmount) points to redeem your reward points against Vouchers")
            }
        }
    }
    
    @IBAction func redeemButtonClicked(_ sender: Any) {
        if self.rewardResponse?.redeem_emi == false {
            CommonAlert.shared().showAlert(message: "You are currently not eligible to redeem your reward amount")
        }
        else if getTotalRewardsPoints() <= 0 {
            CommonAlert.shared().showAlert(message: "No amount to redeem")
        }
        else {
            if StoredData.shared().getRedeemPercentile(redeemValue: getTotalRewardsPoints(), emiVoucherAmount: Double(StoredData.shared().redeemMultipleAmount)) > 0
            {
                CommonHandler.shared().moveToPaymentScreen()
            }
            else {
                CommonAlert.shared().showAlert(message: "Earn \(StoredData.shared().redeemMultipleAmount) points to redeem your reward points against EMI")
            }
        }
    }
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        if self.textPopupView == nil
        {
            let msg = "<html><body><center><p>You can use your Rewards by redeeming against your EMI or Vouchers</p><p>Earn \(StoredData.shared().redeemMultipleAmount) points to redeem your reward amount against EMI or Vouchers</p></center></body></html>"
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Redeem Rewards", message: msg, showCloseButton: true, showHeaderImage: true, headerImage: "loan_mobile", showNextButton: false)
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
    
    private func getReferalDataService(autoHandleLoader: Bool? = nil) {
        let param: [String: Any] = ["mode" : "referral_data"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: autoHandleLoader, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let status = dictionary["status"] as? Bool, status == true
                {
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: RewardModel.self) { data in
                        self.rewardResponse = data
                        self.setReferralData()
                    }
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func getStashPointsDataService() {
        let param: [String: Any] = ["mode" : "get_cashback_transactions"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            //{"http_code":200,"message":"No data found","landing_page":null}
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let array = dictionary["cashback_transactions"] as? [[String : Any]], !array.isEmpty
                {
                    CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: StashPointsModel.self) { data in
                        self.stashPointsResponse = data
                        self.setGroupMonthWiseStashPointsData()
                    }
                }
            }
            
            self.manageNoDataLabel()
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension MyRewardsVC: MRRCViewDelegate {
    
    func refreshReferralData() {
        getReferalDataService()
    }
}
